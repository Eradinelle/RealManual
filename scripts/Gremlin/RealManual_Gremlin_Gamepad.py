import logging # reports input and output failures without flooding the gremlin log
import math # rejects non-finite axis readings
import threading # serializes event and periodic output writes

import win32api # reads the current windows level of each configured signal key
from dill import DILL, GUID # queries gremlin's native joystick backend by device identity
from gremlin.config import Configuration # reads the same axis calibration settings as gremlin
from gremlin.mode_manager import ModeManager # checks the active mode during periodic updates
from gremlin.types import InputType # identifies physical and virtual input types
from gremlin.user_script import KeyboardVariable, ModeVariable, PhysicalInputVariable, VirtualInputVariable, periodic # exposes profile variables and callbacks
from gremlin.util import create_calibration_function # converts raw backend readings to calibrated signed values

active_mode = ModeVariable("Operating mode", "Select the active gamepad mode", False) # selects the single gremlin mode used by the pedal controller
accelerator_input = PhysicalInputVariable("Gamepad R2", "Select the physical R2 trigger axis", False, [InputType.JoystickAxis]) # identifies the original accelerator axis
brake_input = PhysicalInputVariable("Gamepad brake", "Select the physical right-stick vertical axis", False, [InputType.JoystickAxis]) # identifies the original brake axis
reverse_key = KeyboardVariable("Reverse signal (F23)", "Capture RealManual F23", False) # selects the configured reverse signal
reverse_clutch_key = KeyboardVariable("Reverse clutch signal (F22)", "Capture RealManual F22", False) # selects the configured reverse-clutch signal
engine_off_key = KeyboardVariable("Engine off signal (F21)", "Capture the RealManual engine-off signal", False) # selects the configured engine-off inhibition signal
throttle_output = VirtualInputVariable("vJoy throttle", "Select vJoy Device 1 / Y Axis", False, [InputType.JoystickAxis]) # selects the virtual forward-driving axis
brake_output = VirtualInputVariable("vJoy brake/reverse", "Select vJoy Device 1 / Z Axis", False, [InputType.JoystickAxis]) # selects the virtual brake/reverse axis
handbrake_output = VirtualInputVariable("vJoy reverse handbrake", "Select vJoy Device 1 / Button 30", False, [InputType.JoystickButton]) # selects the reverse-specific virtual handbrake button

ACCEL_RELEASED = -1.0 # calibrated r2 value at rest
ACCEL_PRESSED = 1.0 # calibrated r2 value at full travel
BRAKE_RELEASED = 0.0 # calibrated right-stick value at center
BRAKE_PRESSED = 1.0 # calibrated right-stick value at full downward travel
HANDBRAKE_THRESHOLD = 0.20 # normalized brake travel that engages the reverse handbrake
REFRESH_INTERVAL = 0.02 # periodic recovery interval in seconds

state_lock = threading.Lock() # prevents overlapping updates of the shared virtual device
logger = logging.getLogger("user") # sends diagnostics to gremlin's user log
last_fault = None # suppresses repeated reports of the same failure


def clamp(value, minimum, maximum): # constrains a numeric value to the specified interval
    return max(minimum, min(maximum, value)) # limits both ends without changing valid values


def normalize_axis(value, released, pressed): # converts either axis polarity into 0..1 actuation
    if released == pressed: # an identical endpoint cannot describe pedal travel
        raise ValueError("Pedal calibration endpoints must be distinct") # prevents division by zero and invalid driving output
    return clamp((value - released) / (pressed - released), 0.0, 1.0) # supports increasing and decreasing axes


def read_axis(variable): # reads current backend data instead of the last script callback
    device_id = variable.device_guid # obtains the configured physical device uuid
    axis_id = variable.input_id # obtains the gremlin axis identifier, not its display order
    if device_id is None or variable.input_type != InputType.JoystickAxis: # rejects missing or non-axis bindings
        raise ValueError("Physical pedal axis is not configured") # prevents reading an unintended source
    guid = GUID.from_uuid(device_id) # converts the profile uuid into the native backend identifier
    if not DILL.device_exists(guid): # checks that the source is still present even if gremlin retains cached state
        raise RuntimeError(f"Pedal device {device_id} is unavailable") # triggers neutral output rather than replaying stale pedal travel
    info = DILL.get_device_information_by_guid(guid) # obtains the device's current axis layout
    if not any(entry.axis_index == axis_id for entry in info.axis_map[:info.axis_count]): # confirms the configured physical axis exists
        raise ValueError(f"Axis {axis_id} is unavailable on {device_id}") # avoids interpreting an invalid axis as a centered pedal
    raw = DILL.get_axis(guid, axis_id) # requests the backend's current raw axis position
    if not math.isfinite(raw) or not -32768 <= raw <= 32767: # checks the signed directinput range before calibration
        raise ValueError(f"Invalid raw axis reading: {raw}") # refuses a malformed reading
    calibration = Configuration().get_calibration(device_id, axis_id) # retrieves the saved gremlin calibration for the same axis
    value = create_calibration_function(*calibration)(raw) # applies gremlin's signed -1..1 transformation
    if not math.isfinite(value) or not -1.0 <= value <= 1.0: # checks the calibrated value before routing
        raise ValueError(f"Invalid calibrated axis reading: {value}") # fails closed if calibration produces an invalid result
    return value # returns the current calibrated physical position


def read_signals(): # reconstructs the complete signal state from windows rather than persistent event latches
    keys = (reverse_key, reverse_clutch_key, engine_off_key) # maintains the existing reverse, clutch and off order
    codes = tuple(getattr(key.value, "virtual_code", 0) for key in keys) # reads each configured windows virtual-key code
    if len(set(codes)) != 3 or any(not 0x70 <= code <= 0x87 for code in codes): # requires three distinct f1-f24 signals
        raise ValueError("Configure three distinct F1-F24 RealManual signal keys") # prevents ambiguous or missing routing signals
    return tuple(bool(win32api.GetAsyncKeyState(code) & 0x8000) for code in codes) # tests the current down bit for all three keys


def report_fault(message): # logs the first occurrence of a failure and any later recovery
    global last_fault # retains only diagnostic state, not physical input or signal state
    if message == last_fault: # skips identical repeated reports on the periodic thread
        return # avoids excessive log writes while a controller remains unavailable
    if message is None: # a complete successful update clears the previous fault
        logger.info("RealManual pedal routing recovered") # records recovery once
    else: # a new or changed failure needs attention
        logger.error("RealManual pedal routing: %s", message) # records a useful diagnostic message
    last_fault = message # remembers the current diagnostic condition


def write_outputs(throttle, brake, handbrake): # assigns the three exclusive virtual outputs
    throttle_output.remap(throttle) # writes the negative-going virtual accelerator
    brake_output.remap(brake) # writes the positive-going virtual brake/reverse axis
    handbrake_output.remap(handbrake) # writes the reverse-specific digital brake button


def release_outputs(): # attempts to release every output independently after a failure
    errors = [] # collects individual release failures for the diagnostic log
    for output, value in ((throttle_output, 0.0), (brake_output, 0.0), (handbrake_output, False)): # centers both axes and releases the button
        try: # a failure of one output must not prevent releasing the others
            output.remap(value) # attempts the neutral assignment
        except Exception as exc: # handles backend or vjoy ownership failures
            errors.append(str(exc)) # retains details for the log without blocking other releases
    return "; ".join(errors) # returns an empty string when every neutral assignment succeeds


def publish_outputs(force_engine_off=False): # samples the inputs and publishes one serialized routing decision
    try: # any unreadable input or failed write must trigger a neutral-output attempt
        if ModeManager().current.name != active_mode.value: # periodic callbacks are not automatically limited to the selected mode
            write_outputs(0.0, 0.0, False) # does not drive the device outside the selected operating mode
            return # resumes normal sampling when the configured mode becomes active
        if force_engine_off: # honors an engine-off press immediately even if windows has not updated its key level yet
            write_outputs(0.0, 0.0, False) # inhibits driving and the reverse handbrake without waiting for an axis read
            report_fault(None) # clears any previous write fault after a successful inhibition
            return # the next refresh independently checks the actual current signal levels
        reverse, reverse_clutch, engine_off = read_signals() # recovers missed press and release events, including on reactivation
        if engine_off: # f21 always overrides either reverse signal
            write_outputs(0.0, 0.0, False) # neutralizes analog driving and releases the reverse-specific handbrake
            report_fault(None) # acknowledges successful output without maintaining a stale latch
            return # physical pedal positions cannot override the off gate
        if (accelerator_input.device_guid, accelerator_input.input_id) == (brake_input.device_guid, brake_input.input_id): # requires independently readable driving controls
            raise ValueError("Gamepad accelerator and brake must use distinct physical axes") # avoids applying both driving controls from one axis
        gas = normalize_axis(read_axis(accelerator_input), ACCEL_RELEASED, ACCEL_PRESSED) # normalizes current r2 travel
        brake = normalize_axis(read_axis(brake_input), BRAKE_RELEASED, BRAKE_PRESSED) # clamps upward ignition motion to zero braking
        if reverse_clutch: # f22 takes priority over f23 when reverse and clutch-neutral overlap
            write_outputs(-gas, 0.0, brake >= HANDBRAKE_THRESHOLD) # enables forward blips in neutral and retains digital braking
        elif reverse: # f23 routes the accelerator to the game's reverse axis
            write_outputs(0.0, gas, brake >= HANDBRAKE_THRESHOLD) # inhibits forward throttle and converts physical brake travel into a handbrake
        else: # no active signal means normal forward or neutral driving
            write_outputs(-gas, brake, False) # restores independent throttle and brake and releases the reverse button
        report_fault(None) # marks the complete input/output transaction successful
    except Exception as exc: # handles device loss, bad configuration, unreadable signals or vjoy write failures
        release_error = release_outputs() # tries to center both driving axes and release the virtual button independently
        report_fault(f"{exc}; neutral output failed: {release_error}" if release_error else str(exc)) # reports failure without stopping periodic recovery


@accelerator_input.decorator(active_mode) # wakes routing immediately on an accelerator change
def on_accelerator(event): # samples both current driving axes rather than retaining a possibly stale event value
    with state_lock: # prevents the periodic thread from writing concurrently
        publish_outputs() # reevaluates current physical inputs and signal levels


@brake_input.decorator(active_mode)
def on_brake(event):
    with state_lock:
        publish_outputs()


@reverse_key.decorator(active_mode)
def on_reverse_key(event):
    with state_lock:
        publish_outputs()


@reverse_clutch_key.decorator(active_mode)
def on_reverse_clutch_key(event):
    with state_lock:
        publish_outputs()


@engine_off_key.decorator(active_mode)
def on_engine_off_key(event):
    with state_lock:
        publish_outputs(force_engine_off=bool(event.is_pressed)) # prioritizes the press; later refreshes use authoritative key levels


@periodic(REFRESH_INTERVAL) # resamples physical inputs and signals every 20 milliseconds while gremlin is active
def refresh_outputs(): # recovers held inputs and missed signal events even without physical movement
    with state_lock: # serializes periodic writes with all event callbacks
        publish_outputs() # rebuilds the current output decision from fresh input samples
