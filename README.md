# Called It

A prediction journal for crypto markets. You make a call, the app scores it for you, and your hit rate follows you around.

Built for BZAN2165, AI-Based iOS Development for All, at Boston College. Fall 2026.

## Demo

[![Watch the demo](screenshots/thumbnail.png)](https://www.youtube.com/watch?v=jnBhHiNXbtI)

*60 second walkthrough. Click the image.*

## Screenshots

| My Calls | The Board |
|---|---|
| ![My Calls](screenshots/calls.png) | ![The Board](screenshots/board.png) |

| Markets | Record |
|---|---|
| ![Markets](screenshots/markets.png) | ![Record](screenshots/record.png) |

## What it does

Anyone can say they called the top. Almost nobody keeps the receipt. Called It keeps the receipt.

You write down a prediction, for example "Monero above 385 by December 20th", on any of the top 250 coins, and pick a date for it to resolve. The app pulls live prices and shows how far each open call is from its target, so you can watch a call get closer or drift away. When the resolve date passes, the app checks the real price and marks the call right or wrong on its own. You do not get to grade yourself.

Four tabs:

- **My Calls.** Your private predictions, stored on device, with a hit rate ring at the top that only counts calls that have actually resolved. Swipe right on one to post it to the board, so you only ever type a call once.
- **The Board.** A shared, live feed of calls posted by everyone signed in, pinned to the spot on campus where the call was made. Posting to the board is a public commitment.
- **Markets.** Live prices for the top 250 coins by market cap, searchable, pulled from the CoinGecko API with the real coin artwork.
- **Record.** Your overall record and a breakdown of how you do on each asset, so you can see which coin you are actually good at calling.

## Technologies

- **SwiftUI** for the entire interface. TabView, NavigationStack, List with swipe actions, LazyVGrid, sheets, searchable lists, ContentUnavailableView for empty states, and Liquid Glass throughout.
- **SwiftData** for the private calls. An @Model class, @Query for sorted fetches, and an in-memory ModelContainer so the previews run with sample data.
- **Firebase Authentication** for email and password sign in, with ContentView watching authStateChanges as the front door to the app.
- **Cloud Firestore** for the shared board. @FirestoreQuery gives a live listener, so a call posted on one device appears on another without a refresh.
- **MapKit** for the campus map. Map with a MapCameraPosition framed on Boston College, and a Marker per shared call tinted by its outcome.
- **CoinGecko REST API** for live prices. One request returns the top 250 coins, and that single list is both the menu you pick from and the source of every price the app needs, so it never has to know in advance which coins you care about. Fetched with async and await through a generic Codable client, behind an @Observable view model.
- **Custom shape drawing** for the hit rate ring, built from Circle().trim with a StrokeStyle rather than a stock progress view.

## Running it yourself

This repo does not include `GoogleService-Info.plist`. It is in `.gitignore`, because it points at my Firebase project. If you clone this you will need to:

1. Create your own Firebase project and register an iOS app with your own bundle identifier.
2. Download your `GoogleService-Info.plist` and drag it into the `CalledIt` folder in Xcode.
3. Turn on Email/Password under Authentication, and create a Firestore database.
4. Set your Firestore rules to allow reads and writes for signed in users.

No API key is needed for prices. The CoinGecko endpoint this app uses is public.

## AI reflection

[Reflection video](https://www.youtube.com/watch?v=bcYmUmWY9Rg)

A walkthrough of how I used AI to build this, which parts I did not understand at first, and what I would tell someone starting the course.

## Contact

**Thejas Karthik**
Boston College, Carroll School of Management, Class of 2029
Finance and Entrepreneurship

- LinkedIn: [thejas-karthik](https://www.linkedin.com/in/thejas-karthik-31a601275/)
- GitHub: [karthikt913](https://github.com/karthikt913)
- Email: thejaskarr10@gmail.com
