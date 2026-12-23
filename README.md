# Hotspot Racers

Offline LAN / hotspot top-down racing game for up to 6 players (like Mini Militia, but with cars).

- One phone hosts (turn on its Wi-Fi hotspot, or use a shared router). No internet needed.
- Everyone else joins the same Wi-Fi, opens the app and taps **Join a race**.
- Host picks the track (12 tracks, from short sprints to a 12,000-unit endurance lap), laps, bot count and bot skill (Easy, Normal, Hard, Expert); everyone picks their own car colour.
- Built with plain Flutter (zero packages) for low-end / Android Go phones. APK is built by GitHub Actions.

Controls: drag the on-screen joystick to steer, pull it back to brake. Gas is automatic. The in-race camera is a close, zoomed-in chase view that follows your own car.

Handling: steering is smooth and gets finer at speed. Pull the stick hard at speed and the car drifts (tyre marks and smoke), which lets you take sharp turns faster than gripping them; ease off and the grip comes back. Expert bots follow a racing line, brake to a planned speed profile, drift the tight corners and go around slower cars.
