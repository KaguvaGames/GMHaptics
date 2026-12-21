// The ready effects. Made up by us: nothing is taken from other libraries.
#include "ghp_pattern.h"
#include <cmath>

namespace ghp {

Pattern effect(int kind) {
    Pattern p;
    const auto tap = [&p](double t, double i, double s) { p.taps.push_back({t, i, s}); };
    const auto buzz = [&p](double t, double l, double i, double s, double in = 0, double out = 0) {
        Buzz b;
        b.time = t; b.length = l; b.intensity = i; b.sharpness = s; b.fade_in = in; b.fade_out = out;
        p.buzzes.push_back(b);
    };
    switch (kind) {
    case 0: tap(0, 0.65, 0.6); break;                                                        // Tap
    case 1: tap(0, 0.35, 0.8); break;                                                        // LightTap
    case 2: tap(0, 1, 0.35); break;                                                          // HeavyTap
    case 3: tap(0, 0.7, 0.6); tap(110, 0.7, 0.6); break;                                     // DoubleTap
    case 4: tap(0, 0.55, 0.5); tap(130, 1, 0.75); break;                                     // Success
    case 5: tap(0, 0.9, 0.4); tap(190, 0.6, 0.4); break;                                     // Warning
    case 6: tap(0, 0.8, 0.7); tap(90, 0.8, 0.7); tap(180, 1, 0.6); break;                    // Error
    case 7: tap(0, 1, 0.3); buzz(15, 160, 0.8, 0.15, 0, 140); break;                         // HeavyHit
    case 8:                                                                                  // Explosion
        tap(0, 1, 0.5); tap(45, 1, 0.1);
        buzz(20, 780, 1, 0.05, 0, 700);
        tap(210, 0.6, 0.3); tap(340, 0.45, 0.4); tap(520, 0.3, 0.5);
        break;
    case 9: tap(0, 1, 0.9); buzz(12, 75, 0.7, 0.4, 0, 65); break;                            // Gunshot
    case 10:                                                                                 // Laser
        buzz(0, 220, 0.7, 0.9, 10, 120);
        p.sharpness = {{0, 0.1}, {220, -0.8}};
        break;
    case 11: tap(0, 0.4, 0.2); tap(60, 0.2, 0.5); break;                                     // Footstep
    case 12: tap(0, 0.9, 0.1); buzz(10, 90, 0.5, 0.1, 0, 80); break;                         // Landing
    case 13: tap(0, 0.5, 1); tap(75, 0.8, 1); break;                                         // Coin
    case 14:                                                                                 // PowerUp
        buzz(0, 600, 0.9, 0.5, 500, 0);
        p.sharpness = {{0, -0.4}, {600, 0.4}};
        tap(620, 1, 0.9);
        break;
    case 15:                                                                                 // PowerDown
        buzz(0, 600, 0.9, 0.5, 0, 560);
        p.sharpness = {{0, 0.4}, {600, -0.5}};
        break;
    case 16: {                                                                               // GlassBreak
        tap(0, 1, 1);
        static const double at[] = {35, 62, 81, 118, 149, 171, 214, 262, 301, 365}, how[] = {0.8, 0.5, 0.7, 0.4, 0.6, 0.3, 0.45, 0.25, 0.3, 0.15};
        for (int i = 0; i < 10; ++i) tap(at[i], how[i], 1);
        break;
    }
    case 17: tap(0, 0.6, 0.6); tap(1000, 0.6, 0.6); tap(2000, 0.6, 0.6); buzz(3000, 450, 1, 0.6, 0, 60); break; // Countdown
    // From here on: made to loop, and without curves and fades (except Purr), so that haptics_set_player changes them smoothly on iOS
    case 18:                                                                                 // Engine
        buzz(0, 480, 0.55, 0.2);
        for (int i = 0; i < 8; ++i) tap(i * 60, i % 2 ? 0.7 : 0.85, 0.25);
        p.set_length = 480;
        break;
    case 19: tap(0, 1, 0.15); tap(170, 0.65, 0.1); p.set_length = 860; break;                // Heartbeat
    case 20: {                                                                               // Rain
        unsigned r = 20261220; // always the same rain
        const auto next = [&r] { r = r * 1103515245u + 12345u; return ((r >> 16) & 0x7fff) / 32768.0; };
        for (double t = 0; t < 1960;) {
            const double i = 0.12 + 0.3 * next() * next(), s = 0.6 + 0.4 * next();
            tap(std::floor(t), i, s);
            t += 30 + 75 * next();
        }
        p.set_length = 2000;
        break;
    }
    case 21: buzz(0, 700, 0.4, 0.05, 200, 200); buzz(800, 900, 0.5, 0.05, 250, 300); p.set_length = 1900; break; // Purr
    case 22: buzz(0, 250, 1, 0.8); buzz(500, 250, 1, 0.8); p.set_length = 1000; break;       // Alarm
    default: break;
    }
    p.sort();
    return p;
}

} // namespace ghp
