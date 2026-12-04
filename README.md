# 🍦 Scoopbook

Scoopbook is an iOS app for keeping a personal diary of every ice cream you try.
Sign in, log the flavor, the shop, hard or soft serve, the date, a half-star rating, and a short review.
Find the shop with a Google Places search so it shows on a map, and attach a photo of your scoop.
Your reviews sync to the cloud, so they're still there when you log back in on any device.

## Key Technologies

- **SwiftUI**: the whole interface, including NavigationStack, sheets, swipe-to-delete, and toolbars
- **Firebase Authentication**: email and password sign-up and log-in
- **Cloud Firestore**: stores each review, with `@FirestoreQuery` so the list updates live
- **Firebase Cloud Storage**: stores the photos that go with each review
- **Google Places API (New)** with `GooglePlacesSwift`: searches for ice cream shops by name
- **Apple MapKit**: shows the shop's location with a map marker
- **PhotosUI** (`PhotosPicker`): picks a photo from the user's library
- **Swift Concurrency** (`async`/`await`, `Task`): runs the network calls without freezing the screen

## Screenshots

| Log In | Review List | New Review | Review Detail |
|:---:|:---:|:---:|:---:|
| <img src="screenshots/login.png" width="200" alt="Log in screen"> | <img src="screenshots/list.png" width="200" alt="List of reviews"> | <img src="screenshots/new-review.png" width="200" alt="Blank new review"> | <img src="screenshots/detail.png" width="200" alt="Completed review with map"> |

## 60-Second Demo Video

<!-- TODO: replace VIDEO_ID (in both places) with the ID from your YouTube link -->
[![Watch the Scoopbook demo on YouTube](https://img.youtube.com/vi/VIDEO_ID/maxresdefault.jpg)](https://www.youtube.com/watch?v=VIDEO_ID)

▶️ [Watch the demo on YouTube](https://www.youtube.com/watch?v=VIDEO_ID)

## Contact

**Ava McCann**
- LinkedIn: [linkedin.com/in/ava-mccann](https://www.linkedin.com/in/ava-mccann)
