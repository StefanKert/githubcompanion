# Notifications

## Current Behavior
- Uses `UNUserNotificationCenter` for in-app alerts.
- Sends alerts for new failing checks detected during refresh.
- macOS notifications may require a signed bundle to appear in system settings.

## Iteration Plan
- Add priority tiers (mentions vs failing checks).
- Add quiet hours and notification grouping.
- Add badge counts or menu bar highlights for critical states.

## Testing
- Use `scripts/compile_sign_and_run.sh` to sign and launch the app for system notification testing.

## Screenshots
![Notification example](screenshots/notification-banner.png)
