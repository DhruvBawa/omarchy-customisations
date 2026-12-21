import QtQuick
import QtTest
import "../omacalc/native"
TestCase {
 name: "EmbeddedOmacalc"
 OmacalcBackend { id: calc }
 function enter(keys) { calc.pressKey("clear"); for (var i=0;i<keys.length;i++) calc.pressKey(keys[i]); }
 function test_precedence() { enter(["4","2","*","3","+","7","="]); compare(calc.display,"133") }
 function test_percent() { enter(["2","0","0","+","1","0","%","="]); compare(calc.display,"220") }
 function test_power() { enter(["2","*","3","^","2","="]); compare(calc.display,"18") }
 function test_zeroDivision() { enter(["1","/","0","="]); verify(calc.display.toLowerCase().indexOf("error") !== -1) }
}
