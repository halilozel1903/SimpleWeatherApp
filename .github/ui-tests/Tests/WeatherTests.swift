import XCTest

final class WeatherTests: AppTestCase {
    /// Uses the live weather service.
    func testShowsTheWeatherOfTodayAndTomorrow() throws {
        let field = app.textFields["City"]
        waitFor(field)
        field.tap()
        field.typeText("Istanbul\n")
        waitFor(app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Istanbul, '")).firstMatch)
        sleep(1)
        try screenshot("today")

        app.buttons["Tomorrow"].tap()
        sleep(1)
        try screenshot("tomorrow")
    }

    func testReportsAnUnknownCity() throws {
        let field = app.textFields["City"]
        waitFor(field)
        field.tap()
        field.typeText("Qqqqxyzzy\n")
        waitFor(app.alerts["No weather"])
    }
}
