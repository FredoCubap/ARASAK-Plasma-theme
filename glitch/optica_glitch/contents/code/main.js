/*
    Glitch de apertura y cierre de ventanas.
    El filtro de ventanas parte del efecto "scale" de KWin.

    SPDX-FileCopyrightText: 2018, 2021 Vlad Zahorodnii <vlad.zahorodnii@kde.org>
    SPDX-FileCopyrightText: 2026 Fredo Cuba Pérez
    SPDX-License-Identifier: GPL-2.0-or-later
*/
"use strict";

const OPEN_MS = 200;
const CLOSE_MS = 150;

const blacklist = [
    "ksmserver ksmserver",
    "ksmserver-logout-greeter ksmserver-logout-greeter",
    "ksplashqml ksplashqml",
    // Spectacle fuera, para que no salga animado en sus propias capturas
    "spectacle spectacle",
    "spectacle org.kde.spectacle",
];

class GlitchEffect {
    constructor() {
        this.shader = effect.addFragmentShader(Effect.MapTexture, "glitch.frag");
        effects.windowAdded.connect(this.slotWindowAdded.bind(this));
        effects.windowClosed.connect(this.slotWindowClosed.bind(this));
        effects.windowDataChanged.connect(this.slotWindowDataChanged.bind(this));
    }

    static isTarget(window) {
        if (window.windowClass == "plasmashell plasmashell"
                || window.windowClass == "plasmashell org.kde.plasmashell") {
            return window.hasDecoration;
        }
        if (blacklist.indexOf(window.windowClass) != -1) {
            return false;
        }
        if (window.hasDecoration) {
            return true;
        }
        // Fuera menús, tooltips, avisos, pantalla de bloqueo y ventanas no gestionadas
        if (window.popupWindow || window.lockScreen || window.outline || !window.managed) {
            return false;
        }
        return window.normalWindow || window.dialog;
    }

    // uPhase: 0 -> 1 al abrir, 1 -> 2 al cerrar. Va por animación, así que
    // una ventana puede abrirse mientras otra se cierra.
    run(window, from, to, ms) {
        return animate({
            window: window,
            curve: QEasingCurve.Linear,
            duration: animationTime(ms),
            animations: [{
                type: Effect.ShaderUniform,
                fragmentShader: this.shader,
                uniform: "uPhase",
                from: from,
                to: to
            }]
        });
    }

    slotWindowAdded(window) {
        if (effects.hasActiveFullScreenEffect || !GlitchEffect.isTarget(window) || !window.visible
                || effect.isGrabbed(window, Effect.WindowAddedGrabRole)) {
            return;
        }
        // El shader trabaja sobre una foto tomada ahora mismo, cuando Aurorae aún no
        // ha dibujado el marco. Por eso, a media animación, KWin pinta debajo la
        // ventana real, ya con marco, y la foto se desvanece encima.
        // No vale retrasar el inicio con otra animación: con el efecto ya activo,
        // KWin 6.3 toma la foto vacía.
        const half = animationTime(OPEN_MS / 2);
        window.glitchIn = this.crop(window).concat(this.run(window, 0, 1, OPEN_MS), animate({
            window: window,
            curve: QEasingCurve.Linear,
            duration: half,
            delay: half,
            // sin "from": con él, KWin 6.3 gasta la duración durante el retardo
            animations: [{ type: Effect.CrossFadePrevious, to: 1 }]
        }));
    }

    // El hueco del marco sin pintar trae memoria de vídeo sucia: el shader recorta
    // la foto al contenido. Los valores van fijos en cada animación, no en el shader,
    // porque este se comparte entre ventanas.
    crop(window) {
        const all = window.expandedGeometry;
        const c = window.contentsRect;   // relativo a la ventana, sin marco
        const inner = window.hasDecoration
            ? { x: window.x + c.x, y: window.y + c.y, width: c.width, height: c.height } : all;
        const edges = {
            uLeft: (inner.x - all.x) / all.width,
            uRight: (inner.x + inner.width - all.x) / all.width,
            uTop: (inner.y - all.y) / all.height,
            uBottom: (inner.y + inner.height - all.y) / all.height
        };
        return animate({
            window: window,
            duration: animationTime(OPEN_MS),
            animations: Object.keys(edges).map(name => ({
                type: Effect.ShaderUniform,
                fragmentShader: this.shader,
                uniform: name,
                from: edges[name],
                to: edges[name]
            }))
        });
    }

    slotWindowClosed(window) {
        if (effects.hasActiveFullScreenEffect || !GlitchEffect.isTarget(window) || !window.visible
                || window.skipsCloseAnimation || effect.isGrabbed(window, Effect.WindowClosedGrabRole)) {
            return;
        }
        this.stop(window, "glitchIn");
        window.glitchOut = this.run(window, 1, 2, CLOSE_MS);
    }

    slotWindowDataChanged(window, role) {
        if (!effect.isGrabbed(window, role)) {
            return;
        }
        if (role == Effect.WindowAddedGrabRole) {
            this.stop(window, "glitchIn");
        } else if (role == Effect.WindowClosedGrabRole) {
            this.stop(window, "glitchOut");
        }
    }

    stop(window, name) {
        if (window[name]) {
            cancel(window[name]);
            delete window[name];
        }
    }
}

new GlitchEffect();
