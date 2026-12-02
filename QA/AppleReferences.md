# SDK decisions checked on 2026-11-15

- WidgetKit uses a dedicated extension target, supported families, local timeline entries and widgetURL navigation: [Creating a widget extension](https://developer.apple.com/documentation/widgetkit/creating-a-widget-extension).
- Local recurring schedules are calendar triggers with DateComponents and repeats, processed on the device: [UNCalendarNotificationTrigger](https://developer.apple.com/documentation/usernotifications/uncalendarnotificationtrigger).
- App and widget each include the privacy manifest. App Group-only UserDefaults usage declares approved reason 1C8F.1: [NSPrivacyAccessedAPIType](https://developer.apple.com/documentation/bundleresources/app-privacy-configuration/nsprivacyaccessedapitypes/nsprivacyaccessedapitype), [Required reason APIs](https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api).

No external data API or licensed third-party content is used. The icon was generated for this product with the built-in image_gen tool and the imagegen skill; its final prompt is in `IconPrompt.txt`. It is an opaque 1024px bitmap with no text or brand reference, showing the game’s ball, pegs and target ring.
