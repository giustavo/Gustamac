// Conta janelas de apps Android; quando chegar a zero, espera 2 min e desliga o Android.
var timer = new QTimer();
timer.singleShot = true;
timer.interval = 120000;
var hadAndroid = false;

function isAndroid(w) {
    var c = String(w.resourceClass || "") + " " + String(w.desktopFileName || "");
    return c.toLowerCase().indexOf("waydroid") !== -1;
}
function androidCount() {
    var n = 0, list = workspace.windowList();
    for (var i = 0; i < list.length; i++) if (isAndroid(list[i])) n++;
    return n;
}
function check() {
    if (androidCount() > 0) { hadAndroid = true; timer.stop(); }
    else if (hadAndroid) { timer.start(); }
}
timer.timeout.connect(function () {
    if (androidCount() === 0) {
        hadAndroid = false;
        callDBus("org.gustamac.Compat", "/org/gustamac/Compat", "org.gustamac.Compat", "StopAndroid");
    }
});
workspace.windowAdded.connect(function (w) { if (isAndroid(w)) check(); });
workspace.windowRemoved.connect(function (w) { if (isAndroid(w)) check(); });
