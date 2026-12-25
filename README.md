# Simple Weather App

[![CI](https://github.com/halilozel1903/SimpleWeatherApp/actions/workflows/ci.yml/badge.svg)](https://github.com/halilozel1903/SimpleWeatherApp/actions/workflows/ci.yml)

The weather of today and tomorrow for any city, written in Swift with UIKit and async/await.

| Today | Tomorrow |
| :---: | :---: |
| <img src="docs/screenshots/today.png" width="220" alt="Today"> | <img src="docs/screenshots/tomorrow.png" width="220" alt="Tomorrow"> |

The screenshots show live data.

## How it works

- [`WeatherService.swift`](SimpleWeatherApp/WeatherService.swift) finds the city and reads its forecast from [Open-Meteo](https://open-meteo.com). The service is free for non-commercial use and needs no API key.
- [`Weather.swift`](SimpleWeatherApp/Weather.swift) has the models and turns WMO weather codes into a text and an SF Symbol.
- [`ViewController.swift`](SimpleWeatherApp/ViewController.swift) builds the screen in code. A new search cancels the previous one, and dates use the time zone of the city.

## Build

Open `SimpleWeatherApp.xcodeproj` in Xcode 27 and run the app on iOS 17 or later. There are no dependencies.

Weather data by [Open-Meteo.com](https://open-meteo.com), licensed under CC BY 4.0.
