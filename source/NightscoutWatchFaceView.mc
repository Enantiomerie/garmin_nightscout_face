import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class NightscoutWatchFaceView extends WatchUi.WatchFace {
    var _watchData as WatchData;
    var _renderer as MainRenderer;

    function initialize() {
        WatchFace.initialize();
        _watchData = new WatchData();
        _renderer = new MainRenderer(_watchData.display);
    }

    function onUpdate(dc as Dc) as Void {
        var clockTime = System.getClockTime();
        var deviceSettings = System.getDeviceSettings();
        var hour = clockTime.hour;

        if (deviceSettings.is24Hour == false) {
            hour = hour % 12;

            if (hour == 0) {
                hour = 12;
            }
        }

        var timeText = hour.format("%02d") + ":" + clockTime.min.format("%02d");
        _renderer.draw(dc, timeText);
    }
}
