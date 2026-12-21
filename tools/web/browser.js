/* The motor in a browser: navigator.vibrate, which knows only on and off. The C++ side (src/platform/ghp_web.cpp) decides what to
 * ask for. Desktop browsers have the function too, and it does nothing there: only phones and tablets count.
 */
var GMHaptics_browser = (function () {
    'use strict';
    function phone() {
        var n = navigator;
        if (n.userAgentData && typeof n.userAgentData.mobile === 'boolean' && n.userAgentData.mobile) return true;
        return /Android|iPhone|iPad|iPod/.test(n.userAgent);
    }
    function supported() { return typeof navigator !== 'undefined' && typeof navigator.vibrate === 'function' && phone(); }
    return {
        start: function (E) {
            E.ghp_web_supported(supported() ? 1 : 0);
            if (typeof document !== 'undefined') document.addEventListener('visibilitychange', function () {
                E.ghp_web_away(document.hidden ? 1 : 0);
                if (document.hidden) E.ghp_web_frame(); // no frames come any more: stop it now
            });
            // the engine's own frames: GameMaker asks for events only when the game has set a callback
            if (typeof requestAnimationFrame === 'function') (function next() { E.ghp_web_frame(); requestAnimationFrame(next); })();
        },
        frame: function (E) { E.ghp_web_frame(); },
        vibrate: function (list) {
            // before the first tap Chrome refuses, and writes a warning into the console each time
            if (list.length && navigator.userActivation && !navigator.userActivation.hasBeenActive) return 0;
            try { return navigator.vibrate(list.length ? list : 0) ? 1 : 0; } catch (e) { return 0; }
        }
    };
})();
