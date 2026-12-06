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
        trendDirection = 5;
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
        watchBatteryState = 4;
        phoneBatteryText = "50%";
        phoneBatteryState = 3;
        pumpBatteryText = "25%";
        pumpBatteryState = 2;
        saText = "4 d";
        saState = 4;
        caText = "2 d";
        caState = 4;
        raText = "2 d";
        raState = 4;
        watchToPhone = 4;
        phoneToNightscout = 4;
        nightscoutToSource = 4;
        cgmDataState = 4;
        pumpDataState = 4;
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
            pumpDataState = 2;
            caState = 2;
        } else if (PREVIEW_SCENARIO == 3) {
            phoneToNightscout = 3;
            nightscoutToSource = 0;
            cgmDataState = 0;
            pumpDataState = 0;
        } else if (PREVIEW_SCENARIO == 4) {
            reservoirText = "0 U";
            reservoirState = 0;
            pumpDataState = 3;
            nightscoutToSource = 3;
            pumpCriticalReason = 1;
        } else if (PREVIEW_SCENARIO == 5) {
            cgmText = "--";
            cgmUnit = "";
            cgmAgeText = "--";
            deltaText = "";
            trendDirection = 3;
            cgmVisualState = 2;
            cgmOverlay = 2;
            cgmDataState = 0;
            pumpDataState = 0;
            watchToPhone = 0;
            phoneToNightscout = 0;
            nightscoutToSource = 0;
            reservoirText = "--";
            reservoirState = 1;
            watchBatteryText = "--";
            watchBatteryState = 0;
            phoneBatteryText = "--";
            phoneBatteryState = 0;
            pumpBatteryText = "--";
            pumpBatteryState = 0;
            saText = "--";
            saState = 0;
            caText = "--";
            caState = 0;
            raText = "--";
            raState = 0;
        }
    }
}

class WatchData {
    var display as DisplayState;

    function initialize() {
        display = new DisplayState();
    }
}
