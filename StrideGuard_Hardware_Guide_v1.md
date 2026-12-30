# StrideGuard hardware guide V1

## Prototype scope

This design is for a supervised tabletop demonstration. The purchased shaft, attachments, mounts and printed parts have no verified load rating. Do not ask anyone to walk blindfolded with it or rely on it for navigation. Use a stationary obstacle board for the expo. A qualified orientation and mobility specialist should guide any later controlled evaluation with intended users.

## Components and budget

Illustrative target costs in INR, subject to local quotes and printing availability.

| Component | Target |
|---|---:|
| ESP32 development board | 450 |
| Three HC-SR04 modules | 300 |
| 12 mm coin motor | 100 |
| Suitable motor driver with flyback protection | 90 |
| Protected regulated power source | 550 |
| Purchased shaft and tip | 450 |
| Printed enclosure and grip | 450 |
| Switch, button, buzzer, LED, resistors, wires and fasteners | 220 |
| Total | 2,610 |

This leaves ₹390 against a ₹3,000 ceiling. Actual costs may exceed it. Obtain quotes before buying and allow for printing revisions.

## Mechanical layout

The nominal assembly is 1,100 mm tall with an 838 mm shaft inserted 18 mm into the housing. Adjust shaft length to the individual user. The housing is 72 × 54 × 150 mm and the grip is 130 mm tall. The left, center and right sensor cradles aim approximately 20° left, forward and 20° right. They sit at different heights. The ESP32, power source, motor driver and buzzer are representative envelopes in the cutaway. A side selector chooses Cane or Support. The coin motor sits against the front grip wall and the SOS button is recessed on the side.

Measure real boards, connectors, switch, buzzer, motor and battery before printing. The CAD does not include production mounting clips, strain relief, complete wire routing or a verified shaft clamp. Design suitable mounts and a mechanically tested shaft and grip fastening system. Do not rely on a friction fit or printed plastic to carry body weight.

## Wiring for a physical bench prototype

| Signal | ESP32 GPIO |
|---|---|
| Left trigger / echo | 16 / 34 |
| Center trigger / echo | 17 / 35 |
| Right trigger / echo | 18 / 32 |
| Motor driver control | 23 |
| SPDT mode switch common | 26 |
| SOS button to ground | 27 |
| Local buzzer control | 25 |
| SOS LED through 330 Ω resistor | 4 |

Use a compatible regulated 5 V supply for HC-SR04 modules and a common ground. Each 5 V echo needs a level reduction before the ESP32 input. One example is 1 kΩ from echo to the input and 1.8 kΩ from input to ground. Verify actual voltages. Connect the SPDT switch ends to ground and 3.3 V so the input never floats. Use a motor driver rated for the motor voltage and stall current, with appropriate flyback protection. Never connect a coin motor directly to a GPIO. Use a suitable buzzer driver if its current exceeds the GPIO rating. Check the specific ESP32 board's power input and all component ratings. Use the protected supply manufacturer's charging instructions.

The Wokwi circuit is simplified and connects echo and the virtual motor directly for simulation. It is not a physical wiring diagram. For a suitable active buzzer, set `WOKWI_SIMULATION` to 0 in a separate hardware copy of the sketch. A passive buzzer needs appropriate tone generation instead. Test the actual driver and buzzer before assembly.

## Assembly and bench checks

1. Print a small sensor cradle and grip fit sample first. Check transducer clearance, PCB retention and cable bends.
2. Fit and secure the boards, driver and protected power source with insulated mounts. Keep the rear lid removable.
3. Route sensor and grip wires with strain relief. Fit the coin motor against the front wall without crushing it. Check that the recessed SOS button cannot be pressed during normal gripping.
4. Verify power rails and echo levels before connecting the ESP32. Test one sensor at a time, then all three in sequence.
5. Use a ruler and a flat target at 120, 60 and 25 cm. Confirm the motor gives one, two and three pulses. Check no-echo behavior and test Support mode.
6. Hold SOS for two seconds and check the local buzzer and LED. Press again to silence. This does not contact emergency services.
7. Check sensor interference, angled or soft surfaces, narrow objects, sunlight, mounting stability, water exposure, comfort, battery runtime and missed detections. Record results before considering supervised user evaluation.

## Known limitations

Ultrasonic sensors can miss thin, soft, angled or low objects and cannot reliably detect steps, drop-offs or traffic. The sensors are near the handle and do not cover all heights or directions. A single motor indicates proximity only. A missing echo is treated as no valid reading and may produce no warning. The sensor loop uses a 25 ms echo timeout and sequential pings, so response is delayed. Haptic comfort, motor strength and patterns need testing with intended users. Real-world effectiveness and safe independent walking remain unverified.

