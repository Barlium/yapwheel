# Features

Every function and safety rule with its main file and one test. Search the tests
for the ID to find more.

| ID | Function | Code | Test file | Test |
|---|---|---|---|---|
| F-01 | Robot address with default | `lib/features/settings/address_card.dart` | `test/features/settings_test.dart` | settings F-01, F-02 the address is checked and saved |
| F-02 | Address check | `lib/core/protocol/host_rule.dart` | `test/data/settings_test.dart` | F-02 host rule of the original |
| F-03 | Connect and disconnect | `lib/core/control/control_session.dart` | `test/session/control_session_test.dart` | F-03 disconnected, connecting, waiting, ready |
| F-04 | Connection messages | `lib/features/connect/connecting_screen.dart` | `test/features/app_test.dart` | F-04 the first step runs until TCP stands, cancel works |
| F-05 | Four directions, diagonals, opposites cancel out | `lib/core/input/drive_input.dart` | `test/core/input/drive_input_test.dart` | arrows and keys F-05 opposite directions cancel out, like in the original |
| F-06 | WASD and arrow keys | `lib/features/cockpit/cockpit_keys.dart` | `test/features/cockpit_test.dart` | keyboard F-06 WASD and arrow keys drive, F-08 repeats are ignored |
| F-07 | Space stops, T talks | `lib/features/cockpit/cockpit_keys.dart` | `test/features/talk_test.dart` | F-07 holding T talks |
| F-08 | Key repeats are ignored | `lib/features/cockpit/cockpit_keys.dart` | `test/features/cockpit_test.dart` | keyboard F-06 WASD and arrow keys drive, F-08 repeats are ignored |
| F-09 | Speed 1 to 31 | `lib/features/cockpit/speed_widgets.dart` | `test/features/cockpit_test.dart` | F-09, N-07 the slider ends at the limit |
| F-10 | Stop | `lib/features/cockpit/stop_button.dart` | `test/features/cockpit_test.dart` | joystick SAFE-7 a second finger on Stop wins |
| F-11 | Live camera, always the newest picture | `lib/core/camera/camera_engine.dart` | `test/core/camera/camera_engine_test.dart` | F-11 of several pictures at once only the newest counts |
| F-12 | Hint when the picture freezes | `lib/session/camera_feed.dart` | `test/session/camera_feed_test.dart` | F-12 frozen after more than 2 s |
| F-13 | Camera reconnects after 2 s | `lib/core/camera/camera_engine.dart` | `test/core/camera/camera_engine_test.dart` | F-13 reconnects 2 s after the end, again and again |
| F-14 | Hold to talk | `lib/core/audio/audio_controller.dart` | `test/features/talk_test.dart` | F-14 a very short press leaves nothing running |
| F-15 | Talk volume works at once | `lib/core/audio/audio_controller.dart` | `test/core/audio/audio_controller_test.dart` | talking F-15 the volume changes while talking |
| F-16 | Smoothed battery | `lib/core/telemetry/battery_estimate.dart` | `test/core/telemetry/battery_estimate_test.dart` | F-16 ignores a spike and follows a lasting change |
| F-17 | Wi-Fi strength | `lib/features/cockpit/status_widgets.dart` | `test/features/cockpit_test.dart` | F-16, F-17 shows battery and Wi-Fi, unknown as a dash |
| F-18 | Losing the focus stops | `lib/session/robot_session.dart` | `test/features/app_test.dart` | SAFE-6 joystick: inactive stops |
| F-19 | Full screen, screen stays on | `lib/session/robot_session.dart` | `test/features/app_test.dart` | F-19 the cockpit fills the screen and keeps it awake |
| F-20 | Settings are saved | `lib/data/settings_repository.dart` | `test/data/settings_test.dart` | F-20 everything survives saving and loading |
| F-21 | Wrong stored values become the default | `lib/data/app_settings.dart` | `test/data/settings_test.dart` | F-21 wrong stored values become the default |
| N-01 | Joystick | `lib/features/cockpit/joystick_pad.dart` | `test/core/input/drive_input_test.dart` | joystick N-01 up is forwards, right is right, full strength at the edge |
| N-02 | Tilt while holding | `lib/features/cockpit/tilt_pad.dart` | `test/core/input/drive_input_test.dart` | tilt N-02 all directions with the screen turned 0 times |
| N-03 | Portrait and landscape | `lib/features/cockpit/cockpit_portrait.dart` | `test/features/cockpit_test.dart` | fits 390.0x844.0 at 200 % in de |
| N-04 | Guided connecting with help | `lib/features/connect/failure_screen.dart` | `test/features/app_test.dart` | failure N-04 unreachable shows the best help first |
| N-05 | Own sounds | `lib/session/sound_library.dart` | `test/features/sounds_test.dart` | N-05 plays, counts down, ends by tapping again |
| N-06 | Photo into the gallery | `lib/session/robot_session.dart` | `test/features/talk_test.dart` | N-06 photo saves the original JPEG |
| N-07 | Speed limit | `lib/core/input/drive_input.dart` | `test/core/input/drive_input_test.dart` | tuning N-07 the limit wins over the speed |
| N-08 | Left-handed, vibration, inverted directions | `lib/features/drive_settings/drive_settings_screen.dart` | `test/features/settings_test.dart` | drive settings N-08 all switches are saved |
| N-09 | Practice mode | `lib/platform/simulated_robot.dart` | `test/features/settings_test.dart` | N-09 practice mode starts from the settings and ends with its robot |
| N-10 | Diagnostics and report | `lib/features/diagnostics/diagnostics_screen.dart` | `test/features/settings_test.dart` | N-10 diagnostics shows real values and shares them |
| N-11 | Connects automatically | `lib/app.dart` | `test/features/app_test.dart` | N-11 connects at the start, once |
| N-12 | German and English | `lib/features/settings/language_screen.dart` | `test/features/settings_test.dart` | N-12 the language changes at once |
| N-13 | Button for the source code | `lib/features/settings/source_card.dart` | `test/features/settings_test.dart` | N-13 source code opens the browser at once without the robot |
| N-14 | Privacy text offline | `lib/features/settings/legal_screen.dart` | `test/ui/privacy_test.dart` | N-14 PRIVACY.md says the same as the app |
| N-15 | Two looks: Clean and Comic | `lib/features/settings/look_card.dart` | `test/features/look_test.dart` | N-15 the look changes at once and is saved |
| N-16 | Import of other audio formats with progress and cancel | `lib/platform/io/channel_audio_decoder.dart` | `test/features/sounds_test.dart` | N-16 other formats: progress, then a new sound |
| SAFE-1 | Locked until the first status | `lib/core/control/control_engine.dart` | `test/core/control/control_engine_test.dart` | SAFE-1 driving stays locked until the first status |
| SAFE-2 | Locks after 2 s without a status | `lib/core/control/control_engine.dart` | `test/core/control/control_engine_test.dart` | SAFE-2 status 1999 ms old: driving, 2001 ms: neutral |
| SAFE-3 | Locks after 0.75 s without the screens | `lib/core/control/control_engine.dart` | `test/network/control_isolate_test.dart` | SAFE-3 a blocked main isolate stops the robot |
| SAFE-4 | Never drives on by itself | `lib/core/control/control_engine.dart` | `test/core/control/control_engine_test.dart` | SAFE-4 after a lock only a new gesture drives |
| SAFE-5 | Release, cancel, leaving and rotating stop | `lib/core/input/drive_input.dart` | `test/features/cockpit_test.dart` | joystick SAFE-5 rotating stops until pressed again |
| SAFE-6 | Every app state but `resumed` stops | `lib/session/robot_session.dart` | `test/features/app_test.dart` | SAFE-6 joystick: inactive stops |
| SAFE-7 | Stop ends everything | `lib/features/cockpit/stop_button.dart` | `test/features/talk_test.dart` | joystick: SAFE-7 Stop also ends talking |
| SAFE-8 | Neutral packet before closing | `lib/core/control/control_engine.dart` | `test/core/control/control_engine_test.dart` | SAFE-8 the last packet before closing is neutral |
| SAFE-9 | Sound only with a fresh status | `lib/core/audio/audio_controller.dart` | `test/core/audio/audio_controller_test.dart` | talking SAFE-9 an old status ends it |
| SAFE-10 | Axes within -31 to 31 | `lib/core/protocol/control_packet.dart` | `test/core/protocol/control_packet_test.dart` | SAFE-10 axes outside -31 to 31 throw |
