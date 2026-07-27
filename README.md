# RootWatch — Mobile App

Flutter mobile app for the RootWatch smart soil, irrigation, and plant
health monitoring system.

## Role in the system

Mirrors the core screens of **RootWatch-FrontEnd** (live dashboard,
trends/forecast, plant health with camera capture, advisory/alerts) for
use in the field on a phone. Consumes the same **RootWatch-BackEnd** REST
API as the web dashboard — no mobile-specific backend logic. Adds two
things the web dashboard doesn't need: push notifications via Firebase
Cloud Messaging for risk alerts, and offline caching of the last-known
readings for when there's no signal in the field.

## Status

Placeholder — app code lands in a later build step, after the web
dashboard and irrigation control are working.

## Tech stack

- Flutter / Dart
- Firebase Cloud Messaging (push notifications)
- Local caching for offline last-known-readings
