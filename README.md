# Vehicle Dashboard

A two-screen SwiftUI iOS application for monitoring electric vehicle information.

## Requirements
1. iOS 18+
2. Xcode 16+

## Build & Run Instructions

1. Clone the repository. 
2. Open `VehicleDashboard.xcodeproj` in Xcode.
3. Select an iOS Simulator running iOS 18+ or later.
4. Build and run the project.
   - No internet connection, CocoaPods, Swift Package Manager dependencies, API keys, or local backend servers are required.

## Assumptions

- The app uses a built-in mock data source instead of a live backend server so it can be run and reviewed immediately without any external setup.
- Refreshing a vehicle on the details screen simulates updated telemetry for online vehicles and updates the last-updated time, while offline vehicles keep their speed at zero.
- Backend responses may occasionally have missing or empty fields, so fallback placeholders are shown instead of letting missing values break the screen.
- If a network failure happens on the initial load, a retry option is shown; if a refresh fails while data is already on screen, the existing vehicle information stays visible alongside an error message.
- If no vehicles are returned by the API, an empty state is shown while still allowing pull-to-refresh.

## Engineering Decisions

- Used MVVM to separate UI code from application logic.
- Kept networking independent of the UI using protocols and a reusable URLSession client.
- Used async/await for asynchronous API requests.
- Used dependency injection to make services easier to replace and mock.
- Used a custom MockURLProtocol with a local JSON file to simulate API responses without requiring an external backend.
- Kept vehicle data synchronized between the list and details screens after refreshing.

## Known Limitations

- **In-Memory Data:** Updated telemetry is stored in memory and resets to the original JSON data when the application is relaunched.
- **No Offline Persistence:** Vehicle information is not saved locally using SwiftData, Core Data, or UserDefaults.
- **Automated Tests:** Unit and UI test cases are not included.
- **Deployment Target:** The application currently supports iOS 18.6 and later.
