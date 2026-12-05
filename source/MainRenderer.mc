import Toybox.Graphics;
import Toybox.Lang;

class MainRenderer {
    var _state as DisplayState;
    var _width as Number = 0;
    var _height as Number = 0;

    function initialize(state as DisplayState) {
        _state = state;
    }

    function draw(dc as Dc, timeText as String) as Void {
        _width = dc.getWidth();
        _height = dc.getHeight();
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        if (_state.pumpDataState == 3) {
            drawCriticalPumpView(dc);
        } else {
            drawTime(dc, timeText);
            drawCgm(dc);
            drawHistory(dc);
            drawTherapyValues(dc);
            drawReservoir(dc);
            drawBatteries(dc);
            drawComponentAges(dc);
            drawDiagnosticChain(dc);
            drawOverlays(dc);
        }
    }

    function drawTime(dc as Dc, timeText as String) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.drawText(_width / 2, 32, Graphics.FONT_SMALL, timeText,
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
        dc.drawText(_width / 2 - 24, 104, Graphics.FONT_NUMBER_THAI_HOT, _state.cgmText,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.drawText(_width / 2 + 82, 92, Graphics.FONT_XTINY, _state.cgmUnit,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        drawTrend(dc, _width / 2 + 82, 118);

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_BLACK);
        dc.drawText(_width / 2, 129, Graphics.FONT_XTINY,
            _state.deltaText + "   " + _state.cgmAgeText,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        if (_state.cgmStrikeThrough) {
            var textWidth = dc.getTextWidthInPixels(_state.cgmText, Graphics.FONT_NUMBER_THAI_HOT);
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
            dc.drawLine(_width / 2 - 24 - textWidth / 2, 104,
                        _width / 2 - 24 + textWidth / 2, 104);
        }
    }

    function drawTrend(dc as Dc, x as Number, y as Number) as Void {
        dc.setColor(Graphics.COLOR_BLUE, Graphics.COLOR_BLACK);
        dc.drawLine(x, y, x + 18, y);
        dc.drawLine(x + 18, y, x + 12, y - 5);
        dc.drawLine(x + 18, y, x + 12, y + 5);
    }

    function drawHistory(dc as Dc) as Void {
        var left = 58;
        var right = _width - 58;
        var top = 156;
        var bottom = 220;

        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_BLACK);
        dc.drawLine(left, 174, right, 174);
        dc.drawLine(left, 210, right, 210);

        dc.setColor(Graphics.COLOR_BLUE, Graphics.COLOR_BLACK);
        var i;
        for (i = 0; i < 12; i++) {
            var x = left + i * (right - left) / 11;
            var value = _state.historyPoints[i];
            var y = bottom - (value - 70) * (bottom - top) / 110;
            if (y < top) { y = top; }
            if (y > bottom) { y = bottom; }
            dc.fillCircle(x, y, 3);
        }
    }

    function drawTherapyValues(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.drawText(_width / 2 - 105, 232, Graphics.FONT_XTINY,
            "Basal " + _state.basalText,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(_width / 2, 232, Graphics.FONT_XTINY,
            "IOB " + _state.iobText,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(_width / 2 + 105, 232, Graphics.FONT_XTINY,
            "COB " + _state.cobText,
            Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function drawReservoir(dc as Dc) as Void {
        var cx = 112;
        var cy = 264;
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_BLACK);
        dc.drawRectangle(cx - 8, cy - 10, 16, 20);
        dc.drawText(cx + 18, cy, Graphics.FONT_TINY,
            "Reservoir " + _state.reservoirText,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function drawBatteries(dc as Dc) as Void {
        drawBatteryOutline(dc, 70, 298, _state.watchBatteryState);
        dc.drawText(82, 298, Graphics.FONT_XTINY, _state.watchBatteryText,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

        drawBatteryOutline(dc, 176, 298, _state.phoneBatteryState);
        dc.drawText(188, 298, Graphics.FONT_XTINY, _state.phoneBatteryText,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

        drawBatteryOutline(dc, 282, 298, _state.pumpBatteryState);
        dc.drawText(294, 298, Graphics.FONT_XTINY, _state.pumpBatteryText,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function drawBatteryOutline(dc as Dc, x as Number, y as Number, state as Number) as Void {
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_BLACK);
        dc.drawRectangle(x - 10, y - 7, 20, 14);
        dc.drawRectangle(x + 10, y - 4, 3, 8);
        if (state == 0) {
            dc.drawLine(x - 7, y - 4, x + 7, y + 4);
            dc.drawLine(x - 7, y + 4, x + 7, y - 4);
        } else if (state == 1) {
            dc.fillRectangle(x - 8, y - 5, 5, 10);
        } else if (state == 2) {
            dc.fillRectangle(x - 8, y - 5, 10, 10);
        } else {
            dc.fillRectangle(x - 8, y - 5, 16, 10);
        }
    }

    function drawComponentAges(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_BLACK);
        dc.drawText(_width / 2 - 100, 328, Graphics.FONT_XTINY,
            "SA " + _state.saText,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(_width / 2, 328, Graphics.FONT_XTINY,
            "CA " + _state.caText,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(_width / 2 + 100, 328, Graphics.FONT_XTINY,
            "RA " + _state.raText,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function drawDiagnosticChain(dc as Dc) as Void {
        if (_state.cgmDataState == 0 && _state.pumpDataState == 0 &&
            _state.watchToPhone == 0 && _state.phoneToNightscout == 0 &&
            _state.nightscoutToSource == 0) {
            return;
        }

        var y = 358;
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_BLACK);
        dc.drawText(_width / 2 - 150, y, Graphics.FONT_XTINY, "W",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawLine(_width / 2 - 142, y, _width / 2 - 118, y);
        dc.drawText(_width / 2 - 105, y, Graphics.FONT_XTINY, "P",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawLine(_width / 2 - 96, y, _width / 2 - 72, y);
        dc.drawText(_width / 2 - 48, y, Graphics.FONT_XTINY, "N",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        if (_state.phoneToNightscout == 3) {
            dc.drawLine(_width / 2 - 38, y, _width / 2 - 14, y);
            drawConnectionStatus(dc, _width / 2 - 105, y, _state.watchToPhone);
            drawConnectionStatus(dc, _width / 2 - 48, y, _state.phoneToNightscout);
            return;
        }

        dc.drawLine(_width / 2 - 38, y, _width / 2 - 14, y);
        dc.drawText(_width / 2, y, Graphics.FONT_XTINY, "S",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        dc.drawText(_width / 2 + 102, y - 10, Graphics.FONT_XTINY, "CGM",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(_width / 2 + 102, y + 10, Graphics.FONT_XTINY, "Pmp",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        drawConnectionStatus(dc, _width / 2 - 105, y, _state.watchToPhone);
        drawConnectionStatus(dc, _width / 2 - 48, y, _state.phoneToNightscout);
        drawConnectionStatus(dc, _width / 2, y, _state.nightscoutToSource);
        drawDataStatus(dc, _width / 2 + 128, y - 10, _state.cgmDataState);
        drawDataStatus(dc, _width / 2 + 128, y + 10, _state.pumpDataState);
    }

    function drawConnectionStatus(dc as Dc, x as Number, y as Number, state as Number) as Void {
        if (state == 3) {
            dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_BLACK);
            dc.drawLine(x - 5, y - 5, x + 5, y + 5);
            dc.drawLine(x - 5, y + 5, x + 5, y - 5);
        } else if (state == 2) {
            dc.setColor(Graphics.COLOR_YELLOW, Graphics.COLOR_BLACK);
            dc.drawLine(x, y - 7, x - 7, y + 6);
            dc.drawLine(x - 7, y + 6, x + 7, y + 6);
            dc.drawLine(x + 7, y + 6, x, y - 7);
        } else if (state == 1) {
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_BLACK);
            drawClock(dc, x, y, 5);
        } else if (state == 4) {
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_BLACK);
            dc.drawLine(x - 6, y, x + 6, y);
        }
    }

    function drawDataStatus(dc as Dc, x as Number, y as Number, state as Number) as Void {
        if (state == 1) {
            drawClock(dc, x, y, 5);
        } else if (state == 2) {
            dc.setColor(Graphics.COLOR_YELLOW, Graphics.COLOR_BLACK);
            dc.drawLine(x, y - 6, x - 6, y + 5);
            dc.drawLine(x - 6, y + 5, x + 6, y + 5);
            dc.drawLine(x + 6, y + 5, x, y - 6);
        } else if (state == 3) {
            dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_BLACK);
            dc.drawLine(x - 5, y - 5, x + 5, y + 5);
            dc.drawLine(x - 5, y + 5, x + 5, y - 5);
        } else if (state == 4) {
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_BLACK);
            dc.drawLine(x - 5, y, x + 5, y);
        }
    }

    function drawOverlays(dc as Dc) as Void {
        if (_state.cgmOverlay == 1) {
            drawClock(dc, _width / 2 + 42, 104, 12);
        } else if (_state.cgmOverlay == 2) {
            drawQuestion(dc, _width / 2 + 42, 104);
        } else if (_state.cgmOverlay == 3) {
            dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_BLACK);
            dc.drawLine(_width / 2 + 30, 92, _width / 2 + 54, 116);
            dc.drawLine(_width / 2 + 30, 116, _width / 2 + 54, 92);
        }
    }

    function drawCriticalPumpView(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.drawText(_width / 2, 28, Graphics.FONT_SMALL, "Pump critical",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_BLACK);
        dc.drawText(_width / 2 - 50, 82, Graphics.FONT_TINY, _state.cgmText,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(_width / 2 - 50, 112, Graphics.FONT_XTINY,
            _state.cgmAgeText,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_BLACK);
        dc.drawRectangle(_width / 2 - 45, 145, 90, 150);
        dc.drawRectangle(_width / 2 - 30, 130, 60, 20);
        dc.drawLine(_width / 2 - 30, 130, _width / 2 - 45, 145);
        dc.drawLine(_width / 2 + 30, 130, _width / 2 + 45, 145);
        dc.fillRectangle(_width / 2 - 38, 238, 76, 20);
        dc.fillRectangle(_width / 2 - 3, 178, 6, 34);
        dc.fillCircle(_width / 2, 224, 4);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.drawText(_width / 2, 322, Graphics.FONT_MEDIUM, "0 U",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        drawDiagnosticChain(dc);
    }

    function drawClock(dc as Dc, x as Number, y as Number, radius as Number) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.drawCircle(x, y, radius);
        dc.drawLine(x, y, x, y - radius + 3);
        dc.drawLine(x, y, x + radius - 3, y);
    }

    function drawQuestion(dc as Dc, x as Number, y as Number) as Void {
        dc.setColor(Graphics.COLOR_YELLOW, Graphics.COLOR_BLACK);
        dc.drawArc(x, y - 4, 7, Graphics.ARC_CLOCKWISE, 20, 330);
        dc.fillCircle(x, y + 8, 2);
    }
}
