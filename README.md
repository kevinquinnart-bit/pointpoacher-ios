# Point Poacher for iPhone

The iPhone app for Point Poacher (https://app.pointpoacher.com).

It is a thin frame: every screen comes from the Point Poacher server, so app changes show on iPhone with no new build.
This project holds only the frame (sign-in through the Premier League's own page, saved accounts, links, start-up
screen). No app code, keys or passwords are kept here.

- Built and tested on a simulated iPhone by GitHub's Mac machines, free because this project is public. The newest report,
  with pictures of every stage: https://github.com/kevinquinnart-bit/pointpoacher-ios/blob/report/README.md
- Deadline reminders and alert cards work on the phone itself. Match alerts from the server, and installing on real
  iPhones through TestFlight, wait for the Apple Developer membership (.github/workflows/testflight.yml).
