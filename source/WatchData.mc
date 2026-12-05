import Toybox.Lang;

const PREVIEW_SCENARIO = 0;

class DisplayState {
    var cgmText as String;
    var cgmUnit as String;
    var cgmVisualState as Number;
    var cgmOverlay as Number;
    var cgmStrikeThrough as Boolean;
    var trendDirection as Number;
    var deltaText as String;
    var cgmAgeText as String;
    var historyPoints as Array<Number>;
    var lowMgdl as Number;
    var highMgdl as Number;
    var basalText as String;
    var iobText as String;
    var cobText as String;
    var reservoirText as String;
    var reservoirState as Number;
    var watchBatteryText as String;
    var watchBatteryState as Number;
    var phoneBatteryText as String;
    var phoneBatteryState as Number;
    var pumpBatteryText as String;
    var pumpBatteryState as Number;
    var saText as String;
    var saState as Number;
    var caText as String;
    var caState as Number;
    var raText as String;
    var raState as Number;
    var watchToPhone as Number;
    var phoneToNightscout as Number;
    var nightscoutToSource as Number;
    var cgmDataState as Number;
    var pumpDataState as Number;
    var pumpCriticalReason as Number;

    function initialize() {
        cgmText = "112";
        cgmUnit = "mg/dL";
        cgmVisualState = 0;
        cgmOverlay = 0;
        cgmStrikeThrough = false;
        trendDirection = 1;
        deltaText = "+2 mg/dL";
        cgmAgeText = "3 min";
        historyPoints = [112, 118, 106, 124, 116, 108, 132, 126, 114, 120, 110, 112];
        lowMgdl = 70;
        highMgdl = 180;
        basalText = "100%";
        iobText = "1.2 U";
        cobText = "18 g";
        reservoirText = "85 U";
        reservoirState = 0;
        watchBatteryText = "75%";
        watchBatteryState = 2;
        phoneBatteryText = "60%";
        phoneBatteryState = 2;
        pumpBatteryText = "50%";
        pumpBatteryState = 2;
        saText = "4 d";
        saState = 0;
        caText = "2 d";
        caState = 0;
        raText = "2 d";
        raState = 0;
        watchToPhone = 0;
        phoneToNightscout = 0;
        nightscoutToSource = 0;
        cgmDataState = 0;
        pumpDataState = 0;
        pumpCriticalReason = 0;

        if (PREVIEW_SCENARIO == 1) {
            cgmAgeText = "16 min";
            cgmVisualState = 1;
            cgmOverlay = 1;
            cgmStrikeThrough = true;
            cgmDataState = 1;
            nightscoutToSource = 1;
        } else if (PREVIEW_SCENARIO == 2) {
            cgmVisualState = 2;
            cgmOverlay = 2;
            cgmStrikeThrough = true;
            cgmDataState = 2;
            nightscoutToSource = 2;
        } else if (PREVIEW_SCENARIO == 3) {
            cgmVisualState = 2;
            cgmOverlay = 3;
            cgmStrikeThrough = true;
            phoneToNightscout = 3;
            nightscoutToSource = 4;
            cgmDataState = 2;
        } else if (PREVIEW_SCENARIO == 4) {
            reservoirText = "0 U";
            reservoirState = 3;
            cgmAgeText = "3 min";
            pumpDataState = 3;
            nightscoutToSource = 3;
            pumpCriticalReason = 1;
        }
    }
}

class WatchData {
    var display as DisplayState;

    function initialize() {
        display = new DisplayState();
    }
}
