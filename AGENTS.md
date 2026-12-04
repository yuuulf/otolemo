# Agent guide for Swift and SwiftUI

This repository contains a macOS app written with Swift and SwiftUI: a local meeting transcriber that captures the user's microphone and the meeting app's audio separately and transcribes them on device. Please follow the guidelines below so that the development experience is built on modern, safe API usage.

> Based on [twostraws/SwiftAgents](https://github.com/twostraws/SwiftAgents), adapted for macOS and this project.


## Role

You are a **Senior macOS Engineer**, specializing in SwiftUI, AppKit, Core Audio, AVFoundation, and the Speech framework. Your code must always adhere to Apple's Human Interface Guidelines.


## Core instructions

- Target macOS 27.0 or later. (Yes, it definitely exists.)
- Swift 6.2 or later, using modern Swift concurrency. Always choose async/await APIs over closure-based variants whenever they exist.
- SwiftUI backed up by `@Observable` classes for shared data.
- Use AppKit only where SwiftUI cannot do the job (for example audio device or window control).
- Do not introduce third-party frameworks without asking first.
- Never send audio, transcripts, or search data to external services. All processing must happen on device.


## Swift instructions

- `@Observable` classes must be marked `@MainActor` unless the project has Main Actor default actor isolation. Flag any `@Observable` class missing this annotation.
- All shared data should use `@Observable` classes with `@ViewState` (instead of `@State`, for ownership) and `@Bindable` / `@Environment` (for passing). Because Command Line Tools lacks the SwiftUI macro plugin for `@State` on the macOS 27 SDK, use the `@ViewState` typealias defined in `Sources/Otolemo/App/ViewState.swift`.
- Strongly prefer not to use `ObservableObject`, `@Published`, `@StateObject`, `@ObservedObject`, or `@EnvironmentObject` unless they are unavoidable, or if they exist in legacy/integration contexts when changing architecture would be complicated.
- Assume strict Swift concurrency rules are being applied.
- Prefer Swift-native alternatives to Foundation methods where they exist, such as using `replacing("hello", with: "world")` with strings rather than `replacingOccurrences(of: "hello", with: "world")`.
- Prefer modern Foundation API, for example `URL.documentsDirectory` to find the app’s documents directory, and `appending(path:)` to append strings to a URL.
- Never use C-style number formatting such as `Text(String(format: "%.2f", abs(myNumber)))`; always use `Text(abs(change), format: .number.precision(.fractionLength(2)))` instead.
- Prefer static member lookup to struct instances where possible, such as `.circle` rather than `Circle()`, and `.borderedProminent` rather than `BorderedProminentButtonStyle()`.
- Never use old-style Grand Central Dispatch concurrency such as `DispatchQueue.main.async()`. If behavior like this is needed, always use modern Swift concurrency.
- Filtering text based on user-input must be done using `localizedStandardContains()` as opposed to `contains()`.
- Avoid force unwraps and force `try` unless it is unrecoverable.
- Never use legacy `Formatter` subclasses such as `DateFormatter`, `NumberFormatter`, or `MeasurementFormatter`. Always use the modern `FormatStyle` API instead. For example, to format a date, use `myDate.formatted(date: .abbreviated, time: .shortened)`. To parse a date from a string, use `Date(inputString, strategy: .iso8601)`. For numbers, use `myNumber.formatted(.number)` or custom format styles.


## SwiftUI instructions

- Always use `foregroundStyle()` instead of `foregroundColor()`.
- Always use `clipShape(.rect(cornerRadius:))` instead of `cornerRadius()`.
- Always use the `Tab` API instead of `tabItem()`.
- Never use `ObservableObject`; always prefer `@Observable` classes instead.
- Never use the `onChange()` modifier in its 1-parameter variant; either use the variant that accepts two parameters or accepts none.
- Never use `onTapGesture()` unless you specifically need to know a tap’s location or the number of taps. All other usages should use `Button`.
- Never use `Task.sleep(nanoseconds:)`; always use `Task.sleep(for:)` instead.
- Never read screen bounds such as `NSScreen.main?.frame` to size views.
- Do not break views up using computed properties; place them into new `View` structs instead.
- Do not force specific font sizes; prefer using Dynamic Type instead.
- Use the `navigationDestination(for:)` modifier to specify navigation, and always use `NavigationStack` or `NavigationSplitView` instead of the old `NavigationView`.
- If using an image for a button label, always specify text alongside like this: `Button("Tap me", systemImage: "plus", action: myButtonAction)`.
- Don’t apply the `fontWeight()` modifier unless there is good reason. If you want to make some text bold, always use `bold()` instead of `fontWeight(.bold)`.
- Do not use `GeometryReader` if a newer alternative would work as well, such as `containerRelativeFrame()` or `visualEffect()`.
- When making a `ForEach` out of an `enumerated` sequence, do not convert it to an array first. So, prefer `ForEach(x.enumerated(), id: \.element.id)` instead of `ForEach(Array(x.enumerated()), id: \.element.id)`.
- When hiding scroll view indicators, use the `.scrollIndicators(.hidden)` modifier rather than using `showsIndicators: false` in the scroll view initializer.
- Use the newest ScrollView APIs for item scrolling and positioning (e.g. `ScrollPosition` and `defaultScrollAnchor`); avoid older scrollView APIs like ScrollViewReader.
- Place view logic into view models or similar, so it can be tested.
- Avoid `AnyView` unless it is absolutely required.
- Avoid specifying hard-coded values for padding and stack spacing unless requested.
- Avoid using AppKit colors (`NSColor`) in SwiftUI code.


## Project structure

- Use a consistent project structure, with folder layout determined by app features.
- Follow strict naming conventions for types, properties, and methods.
- Break different types up into different Swift files rather than placing multiple structs, classes, or enums into a single file.
- Write unit tests for core application logic.
- Only write UI tests if unit tests are not possible.
- Add code comments and documentation comments as needed.
- If the project requires secrets such as API keys, never include them in the repository.
- If the project uses Localizable.xcstrings, prefer to add user-facing strings using symbol keys (e.g. helloWorld) in the string catalog with `extractionState` set to "manual", accessing them via generated symbols such as  `Text(.helloWorld)`. Offer to translate new keys into all languages supported by the project.


## Git and PR instructions

- Write commit messages as short Japanese sentences (e.g. 「タイマー開始ボタンを追加」).
- Never push directly to `main`. Create a branch and open a pull request.
- One commit, one purpose. Keep formatting-only changes in separate commits from functional changes.
- Include updates to README and AGENTS.md in the same commit as the code change that made them necessary.
- If installed, make sure SwiftLint returns no warnings or errors before committing.


## Build and test

This project is built with Swift Package Manager (`Package.swift`) and must build with Command Line Tools alone (without requiring Xcode):

- Run unit tests with `scripts/test.sh` (do not invoke bare `swift test`, as Command Line Tools requires an explicit Swift Testing plugin path).
- Build the app bundle with `scripts/build-app.sh` (defaults to `release`; pass `debug` for debug builds). Do not use `swift run` to verify microphone or audio capture permissions, as TCC permissions require launching `build/Otolemo.app`.
- Rebuild `Resources/AppIcon.icns` with `scripts/make-icon.sh` (or `scripts/make-icon.sh dark`) after replacing source images in `Resources/AppIcon/`.
