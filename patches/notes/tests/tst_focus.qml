import QtQuick
import QtTest
import "../omacalc" as Omacalc

TestCase {
    name: "CalculatorFocus"
    width: 400
    height: 568
    visible: true
    when: windowShown
    Omacalc.Calculator { id: calculator; anchors.fill: parent }
    SignalSpy { id: returned; target: calculator; signalName: "returnToNote" }

    function test_escape_returns_to_note() {
        calculator.focusCalculator()
        tryCompare(calculator, "activeFocus", true)
        keyClick(Qt.Key_Escape)
        compare(returned.count, 1)
    }
}
