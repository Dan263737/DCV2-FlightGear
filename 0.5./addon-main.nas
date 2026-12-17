# DCV2 - Dynamic Cockpit View 2
# FlightGear native Add-on Module entry point.
# Version 0.5.0 - spring-based head motion and smoother recovery.

var main = func(addon) {
    var root = "/sim/dcv2/";

    var read = func(path, fallback) {
        var value = getprop(path);
        if (value == nil) return fallback;
        return value;
    };

    var init = func(path, value) {
        if (getprop(path) == nil) setprop(path, value);
    };

    var clamp = func(value, low, high) {
        if (value < low) return low;
        if (value > high) return high;
        return value;
    };

    # Initialise persistent user settings. On upgrade from 0.4.x, soften shake
    # and add the new motion-strength control without resetting FOV preference.
    init(root ~ "enabled", 1);
    init(root ~ "longitudinal-m-per-g", 0.065);
    init(root ~ "lateral-m-per-g", 0.055);
    init(root ~ "vertical-m-per-g", 0.040);
    init(root ~ "max-translation-m", 0.125);
    init(root ~ "motion-scale", 1.15);

    init(root ~ "shake-scale", 0.22);
    init(root ~ "shake-max-m", 0.0020);
    init(root ~ "shake-max-deg", 0.055);
    init(root ~ "shake-response", 0.22);

    init(root ~ "fov-enabled", 1);
    init(root ~ "fov-deg-per-g", 2.6);
    init(root ~ "fov-max-widen-deg", 16.0);
    init(root ~ "fov-max-zoom-deg", 12.0);
    init(root ~ "fov-attack-response", 0.28);
    init(root ~ "fov-return-response", 0.13);

    var oldVersion = read(root ~ "version", "");
    if (oldVersion != "0.5.0") {
        # The previous shake setting was perceived as too strong. Apply a safer
        # default only once during the version migration; users can change it.
        setprop(root ~ "shake-scale", 0.22);
        if (getprop(root ~ "motion-scale") == nil) setprop(root ~ "motion-scale", 1.15);
    }

    init(root ~ "active", 0);
    init(root ~ "input-valid", 0);
    init(root ~ "shake-level", 0.0);
    init(root ~ "fov-effect-deg", 0.0);
    init(root ~ "fov-active", 0);
    init(root ~ "motion-offset-x-m", 0.0);
    init(root ~ "motion-offset-y-m", 0.0);
    init(root ~ "motion-offset-z-m", 0.0);
    setprop(root ~ "version", "0.5.0");

    # Current additive contributions. Before each write, remove the previous
    # DCV2 contribution so mouse/head-tracker input remains available.
    var lastX = 0.0;
    var lastY = 0.0;
    var lastZ = 0.0;
    var lastHeading = 0.0;
    var lastPitch = 0.0;
    var lastRoll = 0.0;
    var lastFov = 0.0;
    var lastViewNumber = nil;

    # Spring state is [position, velocity]. A slightly underdamped approach
    # gives the head some mass; a more damped return prevents a long float-back.
    var springX = [0.0, 0.0];
    var springY = [0.0, 0.0];
    var springZ = [0.0, 0.0];

    var smoothAx = 0.0;
    var smoothAy = 0.0;
    var smoothAz = 0.0;
    var accelPrimed = 0;
    var shakeEnvelope = 0.0;
    var noiseX = 0.0;
    var noiseY = 0.0;
    var noiseZ = 0.0;
    var noiseHeading = 0.0;
    var noisePitch = 0.0;
    var noiseRoll = 0.0;
    var fovEffect = 0.0;
    var clock = 0.0;

    var dt = 0.04;  # 25 Hz update; simulated-time timer pauses with the sim.

    var applyOffset = func(path, previousEffect, newEffect) {
        var current = read(path, 0.0);
        var base = current - previousEffect;
        setprop(path, base + newEffect);
        return newEffect;
    };

    # Semi-implicit spring integration. Lower damping on acceleration gives a
    # brief inertial overshoot; higher damping while returning makes recovery
    # deliberate but not sluggish. Clamp the state to avoid runaway values.
    var springStep = func(state, target, step, limit) {
        var position = state[0];
        var velocity = state[1];
        var returning = (position * target < 0.0) or (math.abs(target) < math.abs(position));
        var stiffness = 64.0;
        var damping = 10.8;
        if (returning) damping = 14.8;

        var acceleration = (target - position) * stiffness - velocity * damping;
        velocity += acceleration * step;
        velocity = clamp(velocity, -1.8, 1.8);
        position += velocity * step;

        var stateLimit = limit * 1.08;
        if (position > stateLimit) {
            position = stateLimit;
            if (velocity > 0.0) velocity = 0.0;
        }
        if (position < -stateLimit) {
            position = -stateLimit;
            if (velocity < 0.0) velocity = 0.0;
        }

        state[0] = position;
        state[1] = velocity;
        return position;
    };

    var update = func {
        clock += dt;

        var viewNumber = read("/sim/current-view/view-number", -1);
        var internalView = read("/sim/current-view/internal", 0) > 0.5;

        # Do not carry offsets or spring velocity across a view switch.
        if (viewNumber != lastViewNumber) {
            lastViewNumber = viewNumber;
            lastX = 0.0; lastY = 0.0; lastZ = 0.0;
            lastHeading = 0.0; lastPitch = 0.0; lastRoll = 0.0; lastFov = 0.0;
            springX = [0.0, 0.0];
            springY = [0.0, 0.0];
            springZ = [0.0, 0.0];
            fovEffect = 0.0;
            shakeEnvelope = 0.0;
            accelPrimed = 0;
            setprop(root ~ "fov-effect-deg", 0.0);
        }

        var enabled = read(root ~ "enabled", 1) > 0.5;
        var activeView = enabled and internalView;

        var axRaw = getprop("/accelerations/pilot/x-accel-fps_sec");
        var ayRaw = getprop("/accelerations/pilot/y-accel-fps_sec");
        var azRaw = getprop("/accelerations/pilot/z-accel-fps_sec");
        var inputValid = (axRaw != nil) and (ayRaw != nil) and (azRaw != nil);
        setprop(root ~ "input-valid", inputValid);

        var targetX = 0.0;
        var targetY = 0.0;
        var targetZ = 0.0;
        var fovTarget = 0.0;
        var shakeTarget = 0.0;

        if (activeView and inputValid) {
            var axG = axRaw / 32.174;
            var ayG = ayRaw / 32.174;
            var azG = azRaw / 32.174;
            var jerk = 0.0;

            if (!accelPrimed) {
                smoothAx = axG;
                smoothAy = ayG;
                smoothAz = azG;
                accelPrimed = 1;
            } else {
                jerk = math.abs(axG - smoothAx)
                     + math.abs(ayG - smoothAy)
                     + math.abs(azG - smoothAz);

                # Faster filtering when the load is releasing than when it is
                # building. This is the main fix for high-G slow return.
                var alphaX = 0.24;
                var alphaY = 0.24;
                var alphaZ = 0.24;
                if (math.abs(axG) < math.abs(smoothAx) or axG * smoothAx < 0.0) alphaX = 0.43;
                if (math.abs(ayG) < math.abs(smoothAy) or ayG * smoothAy < 0.0) alphaY = 0.43;
                if (math.abs(azG) < math.abs(smoothAz) or azG * smoothAz < 0.0) alphaZ = 0.43;
                smoothAx += (axG - smoothAx) * alphaX;
                smoothAy += (ayG - smoothAy) * alphaY;
                smoothAz += (azG - smoothAz) * alphaZ;
            }

            var motionScale = clamp(read(root ~ "motion-scale", 1.15), 0.0, 1.6);
            targetX = -smoothAy * read(root ~ "lateral-m-per-g", 0.055) * motionScale;
            targetY = (smoothAz + 1.0) * read(root ~ "vertical-m-per-g", 0.040) * motionScale;
            targetZ = smoothAx * read(root ~ "longitudinal-m-per-g", 0.065) * motionScale;

            var limit = read(root ~ "max-translation-m", 0.125);
            targetX = clamp(targetX, -limit, limit);
            targetY = clamp(targetY, -limit, limit);
            targetZ = clamp(targetZ, -limit, limit);

            if (read(root ~ "fov-enabled", 1) > 0.5) {
                fovTarget = axG * read(root ~ "fov-deg-per-g", 2.6);
                fovTarget = clamp(fovTarget,
                    -read(root ~ "fov-max-zoom-deg", 12.0),
                     read(root ~ "fov-max-widen-deg", 16.0));
            }

            var groundShake = math.abs(read("/sim/rendering/headshake/groundshake/result-g", 0.0));
            shakeTarget = clamp(jerk * 1.25 + groundShake * 0.22, 0.0, 1.0);
        } else {
            accelPrimed = 0;
        }

        if (internalView) {
            var motionLimit = read(root ~ "max-translation-m", 0.125) * 1.08;
            springStep(springX, targetX, dt, motionLimit);
            springStep(springY, targetY, dt, motionLimit);
            springStep(springZ, targetZ, dt, motionLimit);
        } else {
            springX = [0.0, 0.0];
            springY = [0.0, 0.0];
            springZ = [0.0, 0.0];
            shakeEnvelope = 0.0;
        }

        var shakeResponse = clamp(read(root ~ "shake-response", 0.22), 0.01, 1.0);
        shakeEnvelope += (shakeTarget - shakeEnvelope) * shakeResponse;
        var shakeScale = clamp(read(root ~ "shake-scale", 0.22), 0.0, 1.0);
        var shakeLevel = shakeEnvelope * shakeScale;

        # Band-limited random motion replaces the old obvious looping sine waves.
        # It is driven by rapid changes and ground bumps, so steady flight settles.
        noiseX += ((rand() * 2.0 - 1.0) - noiseX) * 0.20;
        noiseY += ((rand() * 2.0 - 1.0) - noiseY) * 0.20;
        noiseZ += ((rand() * 2.0 - 1.0) - noiseZ) * 0.20;
        noiseHeading += ((rand() * 2.0 - 1.0) - noiseHeading) * 0.16;
        noisePitch += ((rand() * 2.0 - 1.0) - noisePitch) * 0.16;
        noiseRoll += ((rand() * 2.0 - 1.0) - noiseRoll) * 0.16;

        var shakeMetres = read(root ~ "shake-max-m", 0.0020) * shakeLevel;
        var shakeDegrees = read(root ~ "shake-max-deg", 0.055) * shakeLevel;
        var shakeX = shakeMetres * noiseX;
        var shakeY = shakeMetres * noiseY;
        var shakeZ = shakeMetres * noiseZ;
        var shakeHeading = shakeDegrees * 0.35 * noiseHeading;
        var shakePitch = shakeDegrees * 0.55 * noisePitch;
        var shakeRoll = shakeDegrees * 0.45 * noiseRoll;

        setprop(root ~ "active", activeView and inputValid);
        setprop(root ~ "shake-level", shakeLevel);
        setprop(root ~ "motion-offset-x-m", springX[0]);
        setprop(root ~ "motion-offset-y-m", springY[0]);
        setprop(root ~ "motion-offset-z-m", springZ[0]);

        # FOV has a quicker onset and a softer, but predictable return to base.
        var fovAttack = clamp(read(root ~ "fov-attack-response", 0.28), 0.01, 1.0);
        var fovReturn = clamp(read(root ~ "fov-return-response", 0.13), 0.01, 1.0);
        var fovResponse = fovReturn;
        if (math.abs(fovTarget) > math.abs(fovEffect) or fovTarget * fovEffect < 0.0) {
            fovResponse = fovAttack;
        }
        fovEffect += (fovTarget - fovEffect) * fovResponse;
        setprop(root ~ "fov-effect-deg", fovEffect);
        setprop(root ~ "fov-active", activeView and inputValid and
                (read(root ~ "fov-enabled", 1) > 0.5));

        # Apply DCV2 as an additive layer over the user's current view settings.
        lastX = applyOffset("/sim/current-view/x-offset-m", lastX, springX[0] + shakeX);
        lastY = applyOffset("/sim/current-view/y-offset-m", lastY, springY[0] + shakeY);
        lastZ = applyOffset("/sim/current-view/z-offset-m", lastZ, springZ[0] + shakeZ);
        lastHeading = applyOffset("/sim/current-view/heading-offset-deg", lastHeading, shakeHeading);
        lastPitch = applyOffset("/sim/current-view/pitch-offset-deg", lastPitch, shakePitch);
        lastRoll = applyOffset("/sim/current-view/roll-offset-deg", lastRoll, shakeRoll);
        lastFov = applyOffset("/sim/current-view/field-of-view", lastFov, fovEffect);
    };

    var timer = maketimer(dt, update);
    timer.singleShot = 0;
    timer.simulatedTime = 1;
    timer.start();
    print("[DCV2] Dynamic Cockpit View 2 v0.5.0 loaded; spring motion enabled.");
};
