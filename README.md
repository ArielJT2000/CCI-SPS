# CCI App

Official mobile app of CCI San Pedro Sula. It brings events, announcements, push notifications and live broadcasts into one place for the congregation.

Published on the App Store and Google Play.

## Features

- Announcements and event information
- Push notifications (Firebase Cloud Messaging, with APNs on iOS)
- Live broadcasts streamed inside the app
- Deep links for sharing content
- Single Flutter codebase for iOS, Android and web

## Tech stack

| Layer | Technology |
| --- | --- |
| Mobile and web | Flutter, Dart |
| Backend | AWS serverless: API Gateway, Lambda, DynamoDB, S3 |
| Security and monitoring | IAM, CloudWatch |
| Push notifications | Firebase Cloud Messaging, APNs |
| Hosting (web) | Firebase Hosting |
| Tooling | Git, GitHub Actions |

## Project structure

```
lib/        Flutter app source (UI, state, services)
aws/        Serverless backend (Lambda functions and API configuration)
hosting/    Web hosting configuration
docs/       Setup guides (for example, push notifications on iOS)
ios/ web/ macos/   Platform-specific projects
test/       Tests
```

## Architecture

The app calls a serverless API on AWS (API Gateway and Lambda) that reads and writes data in DynamoDB and serves media from S3. Access is controlled with IAM roles and the services are monitored with CloudWatch. Push notifications are delivered through Firebase.

## Getting started

Requirements: Flutter SDK, Xcode (for iOS), Android Studio (for Android).

```bash
flutter pub get
flutter run
```

Environment values (API URLs, Firebase configuration) are not stored in this repository. See `GUIA_CONFIGURACION.md` for the setup steps, and `docs/FIREBASE_PUSH_SETUP.md` to enable push notifications on iOS.

## My role

I designed and built the app and its backend: the Flutter client, the AWS serverless API, push notifications, and the release process for both app stores.

## Author

Ariel Trochez
GitHub: [ArielJT2000](https://github.com/ArielJT2000)
