import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class MainRenderer {
    var _state as DisplayState;
    var _width as Number = 0;
    var _centerX as Number = 0;

    function initialize(state as DisplayState) {
        _state = state;
    }

    function draw(dc as Dc, timeText as String) as Void {
        _width = dc.getWidth();
        _centerX = _width / 2;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        if (_state.pumpCriticalReason > 0) {
            drawCriticalPumpView(dc, timeText);
        } else {
            drawCgm(dc);
            drawHistory(dc);
            drawTherapyValues(dc);
            drawReservoir(dc);
            drawBatteries(dc);
            drawComponentAges(dc);
            drawDiagnosticChain(dc, 315);
            drawSourceStates(dc, 350);
        }
        drawTime(dc, timeText);
    }

    function drawTime(dc as Dc, timeText as String) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.drawText(_centerX, 30, Graphics.FONT_XTINY, timeText,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function drawCgm(dc as Dc) as Void {
        var cgmColor = Graphics.COLOR_BLUE;
        if (_state.cgmVisualState == 1) {
            cgmColor = Graphics.COLOR_LT_GRAY;
        } else if (_state.cgmVisualState == 2) {
            cgmColor = Graphics.COLOR_YELLOW;
        } else if (_state.cgmVisualState == 3) {
            cgmColor = Graphics.COLOR_RED;
        }

        dc.setColor(cgmColor, Graphics.COLOR_BLACK);
        dc.drawText(_centerX - 24, 91, Graphics.FONT_NUMBER_THAI_HOT, _state.cgmText,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        if (_state.cgmUnit != "") {
            dc.drawText(_centerX + 78, 82, Graphics.FONT_XTINY, _state.cgmUnit,
                Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        }
        drawIcon(dc, _centerX + 76, 99, getTrendIcon(_state.trendDirection));

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_BLACK);
        dc.drawText(_centerX, 127, Graphics.FONT_XTINY,
            _state.deltaText + "   " + _state.cgmAgeText,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        if (_state.cgmStrikeThrough) {
            var textWidth = dc.getTextWidthInPixels(_state.cgmText, Graphics.FONT_NUMBER_THAI_HOT);
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
            dc.drawLine(_centerX - 24 - textWidth / 2, 91,
                        _centerX - 24 + textWidth / 2, 91);
        }

        if (_state.cgmOverlay == 1) {
            drawIcon(dc, _centerX + 38, 84, Rez.Drawables.StatusOldClock);
        } else if (_state.cgmOverlay == 2) {
            drawIcon(dc, _centerX + 38, 84, Rez.Drawables.CgmQuestion);
        } else if (_state.cgmOverlay == 3) {
            drawIcon(dc, _centerX + 38, 84, Rez.Drawables.StatusError);
        }
    }

    function drawHistory(dc as Dc) as Void {
        var left = 54;
        var right = _width - 54;
        var top = 140;
        var bottom = 176;
        var middle = (top + bottom) / 2;

        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_BLACK);
        dc.drawLine(left, top, right, top);
        dc.drawLine(left, middle, right, middle);
        dc.drawLine(left, bottom, right, bottom);

        dc.setColor(Graphics.COLOR_BLUE, Graphics.COLOR_BLACK);
        var i;
        var previousX = left;
        var previousY = historyY(_state.historyPoints[0], top, bottom);
        for (i = 0; i < 12; i++) {
            var x = left + i * (right - left) / 11;
            var y = historyY(_state.historyPoints[i], top, bottom);
            if (i > 0) {
                dc.drawLine(previousX, previousY, x, y);
            }
            dc.fillCircle(x, y, 2);
            previousX = x;
            previousY = y;
        }
    }

    function historyY(value as Number, top as Number, bottom as Number) as Number {
        var boundedValue = value;
        if (boundedValue < _state.lowMgdl) {
            boundedValue = _state.lowMgdl;
        } else if (boundedValue > _state.highMgdl) {
            boundedValue = _state.highMgdl;
        }
        return bottom - (boundedValue - _state.lowMgdl) * (bottom - top) /
            (_state.highMgdl - _state.lowMgdl);
    }

    function drawTherapyValues(dc as Dc) as Void {
        var positions = [_centerX - 105, _centerX, _centerX + 105];
        var labels = ["BASAL", "IOB", "COB"];
        var values = [_state.basalText, _state.iobText, _state.cobText];
        var i;
        for (i = 0; i < 3; i++) {
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_BLACK);
            dc.drawText(positions[i], 190, Graphics.FONT_XTINY, labels[i],
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
            dc.drawText(positions[i], 208, Graphics.FONT_XTINY, values[i],
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }

    function drawReservoir(dc as Dc) as Void {
        var icon = Rez.Drawables.Reservoir;
        if (_state.reservoirState == 1) {
            icon = Rez.Drawables.ReservoirUnknown;
        }

        drawIcon(dc, _centerX - 68, 221, icon);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.drawText(_centerX - 36, 233, Graphics.FONT_XTINY,
            "RES " + _state.reservoirText,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function drawBatteries(dc as Dc) as Void {
        drawBattery(dc, _centerX - 107, _state.watchBatteryText, _state.watchBatteryState);
        drawBattery(dc, _centerX, _state.phoneBatteryText, _state.phoneBatteryState);
        drawBattery(dc, _centerX + 107, _state.pumpBatteryText, _state.pumpBatteryState);
    }

    function drawBattery(dc as Dc, center as Number, value as String, state as Number) as Void {
        drawIcon(dc, center - 38, 249, getBatteryIcon(state));
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_BLACK);
        dc.drawText(center - 10, 261, Graphics.FONT_XTINY, value,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function drawComponentAges(dc as Dc) as Void {
        drawComponentAge(dc, _centerX - 105, "SA", _state.saText, _state.saState);
        drawComponentAge(dc, _centerX, "CA", _state.caText, _state.caState);
        drawComponentAge(dc, _centerX + 105, "RA", _state.raText, _state.raState);
    }

    function drawComponentAge(dc as Dc, center as Number, label as String,
            age as String, state as Number) as Void {
        drawIcon(dc, center - 42, 275, Rez.Drawables.ComponentCannulaSite);
        var color = Graphics.COLOR_LT_GRAY;
        if (state == 2) {
            color = Graphics.COLOR_YELLOW;
        } else if (state == 3) {
            color = Graphics.COLOR_RED;
        } else if (state == 4) {
            color = Graphics.COLOR_WHITE;
        } else if (state == 0) {
            color = Graphics.COLOR_DK_GRAY;
        }
        dc.setColor(color, Graphics.COLOR_BLACK);
        dc.drawText(center - 16, 287, Graphics.FONT_XTINY, label + " " + age,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function drawDiagnosticChain(dc as Dc, y as Number) as Void {
        var watchX = _centerX - 90;
        var phoneX = _centerX - 30;
        var nightscoutX = _centerX + 30;
        var sourceX = _centerX + 90;

        drawLink(dc, watchX, phoneX, y, _state.watchToPhone);
        drawLink(dc, phoneX, nightscoutX, y, _state.phoneToNightscout);
        drawLink(dc, nightscoutX, sourceX, y, _state.nightscoutToSource);

        drawIcon(dc, watchX - 12, y - 12, Rez.Drawables.NodeWatch);
        drawIcon(dc, phoneX - 12, y - 12, Rez.Drawables.NodePhone);
        drawIcon(dc, nightscoutX - 12, y - 12, Rez.Drawables.NodeNightscout);
        drawIcon(dc, sourceX - 12, y - 12, Rez.Drawables.NodeSource);

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_BLACK);
        dc.drawText(watchX, y + 16, Graphics.FONT_XTINY, "W",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(phoneX, y + 16, Graphics.FONT_XTINY, "P",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(nightscoutX, y + 16, Graphics.FONT_XTINY, "N",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(sourceX, y + 16, Graphics.FONT_XTINY, "S",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function drawLink(dc as Dc, start as Number, end as Number, y as Number,
            state as Number) as Void {
        var middle = (start + end) / 2;
        var color = Graphics.COLOR_DK_GRAY;
        if (state == 1) {
            color = Graphics.COLOR_LT_GRAY;
        } else if (state == 2) {
            color = Graphics.COLOR_YELLOW;
        } else if (state == 3) {
            color = Graphics.COLOR_RED;
        } else if (state == 4) {
            color = Graphics.COLOR_GREEN;
        }

        dc.setColor(color, Graphics.COLOR_BLACK);
        dc.drawLine(start + 12, y, end - 12, y);
        drawStatusIcon(dc, middle, y, state);
    }

    function drawSourceStates(dc as Dc, y as Number) as Void {
        var pumpIcon = Rez.Drawables.NodePump;
        if (_state.pumpDataState == 0) {
            pumpIcon = Rez.Drawables.PumpUnknown;
        }

        drawIcon(dc, _centerX - 58, y - 12, Rez.Drawables.NodeCgmSensor);
        drawStatusIcon(dc, _centerX - 22, y, _state.cgmDataState);
        drawIcon(dc, _centerX + 10, y - 12, pumpIcon);
        drawStatusIcon(dc, _centerX + 46, y, _state.pumpDataState);

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_BLACK);
        dc.drawText(_centerX - 45, y + 20, Graphics.FONT_XTINY, "CGM",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(_centerX + 45, y + 20, Graphics.FONT_XTINY, "PUMP",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function drawStatusIcon(dc as Dc, centerX as Number, centerY as Number,
            state as Number) as Void {
        if (state == 1) {
            drawIcon(dc, centerX - 12, centerY - 12, Rez.Drawables.StatusOldClock);
        } else if (state == 2) {
            drawIcon(dc, centerX - 12, centerY - 12, Rez.Drawables.StatusWarning);
        } else if (state == 3) {
            drawIcon(dc, centerX - 12, centerY - 12, Rez.Drawables.StatusError);
        } else if (state == 4) {
            dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_BLACK);
            dc.fillCircle(centerX, centerY, 4);
        } else {
            drawIcon(dc, centerX - 12, centerY - 12, Rez.Drawables.StatusUnknown);
        }
    }

    function drawCriticalPumpView(dc as Dc, timeText as String) as Void {
        dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_BLACK);
        dc.drawText(_centerX, 72, Graphics.FONT_SMALL, "PUMP CRITICAL",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.drawText(_centerX - 30, 104, Graphics.FONT_MEDIUM, _state.cgmText,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(_centerX + 28, 104, Graphics.FONT_XTINY, _state.cgmUnit,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

        drawIcon(dc, _centerX - 24, 128, Rez.Drawables.PumpCritical);
        drawIcon(dc, _centerX - 72, 228, Rez.Drawables.Reservoir);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.drawText(_centerX - 40, 240, Graphics.FONT_TINY,
            "Reservoir " + _state.reservoirText,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

        drawDiagnosticChain(dc, 315);
        drawSourceStates(dc, 350);
    }

    function getTrendIcon(direction as Number) as Lang.ResourceId {
        if (direction == 0) {
            return Rez.Drawables.TrendFallingFast;
        } else if (direction == 1) {
            return Rez.Drawables.TrendFalling;
        } else if (direction == 2) {
            return Rez.Drawables.TrendFallingSlow;
        } else if (direction == 3) {
            return Rez.Drawables.TrendFlat;
        } else if (direction == 4) {
            return Rez.Drawables.TrendRisingSlow;
        } else if (direction == 6) {
            return Rez.Drawables.TrendRisingFast;
        }
        return Rez.Drawables.TrendRising;
    }

    function getBatteryIcon(state as Number) as Lang.ResourceId {
        if (state == 1) {
            return Rez.Drawables.BatteryOutline;
        } else if (state == 2) {
            return Rez.Drawables.BatteryQuarter;
        } else if (state == 3) {
            return Rez.Drawables.BatteryHalf;
        } else if (state == 4) {
            return Rez.Drawables.BatteryThreeQuarters;
        } else if (state == 5) {
            return Rez.Drawables.BatteryFull;
        }
        return Rez.Drawables.BatteryUnknown;
    }

    function drawIcon(dc as Dc, x as Number, y as Number, resource as Lang.ResourceId) as Void {
        var bitmap = WatchUi.loadResource(resource) as BitmapResource;
        dc.drawBitmap(x, y, bitmap);
    }
}
