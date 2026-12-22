if (panels().length === 1) {
    var dock = panels()[0];
    var estado = new Panel;
    estado.location = "bottom"; estado.height = 44;
    dock.widgets().forEach(function (w) {
        if (w.type === "org.kde.plasma.systemtray") estado.addWidget(w);
    });
    // reloj y "mostrar escritorio" no sobreviven al traslado: se crean de nuevo
    dock.widgets().forEach(function (w) {
        if (["org.kde.plasma.digitalclock", "org.kde.plasma.showdesktop", "org.kde.plasma.marginsseparator"].indexOf(w.type) >= 0) w.remove();
    });
    estado.addWidget("org.kde.plasma.digitalclock");
    estado.addWidget("org.kde.plasma.showdesktop");
    dock.height = 56;
    dock.alignment = "center"; dock.lengthMode = "fit"; dock.floating = true; dock.hiding = "dodgewindows";
    estado.alignment = "right"; estado.lengthMode = "fit"; estado.floating = true; estado.hiding = "dodgewindows";
} else {
    print("Hay " + panels().length + " paneles: no se cambia la distribución.\n");
}
