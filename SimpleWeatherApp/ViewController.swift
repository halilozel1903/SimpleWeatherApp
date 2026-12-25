import UIKit

class ViewController: UIViewController, UITextFieldDelegate {
    private let service = WeatherService()
    private var forecast: Forecast?
    private var request: Task<Void, Never>?

    private let cityField = UITextField()
    private let dayControl = UISegmentedControl(items: ["Today", "Tomorrow"])
    private let placeLabel = UILabel()
    private let dateLabel = UILabel()
    private let symbolView = UIImageView()
    private let conditionLabel = UILabel()
    private let temperatureLabel = UILabel()
    private let rangeLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Weather"
        view.backgroundColor = .systemBackground
        layOutViews()
        placeLabel.text = "Enter a city to see its weather."
    }

    // MARK: - UITextFieldDelegate

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        let city = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !city.isEmpty { loadWeather(for: city) }
        return true
    }

    // MARK: - Weather

    private func loadWeather(for city: String) {
        // Only the last search counts.
        request?.cancel()
        request = Task {
            do {
                let forecast = try await service.forecast(for: city)
                if Task.isCancelled { return }
                self.forecast = forecast
                showWeather()
            } catch {
                if Task.isCancelled { return }
                showError(error)
            }
        }
    }

    private func showWeather() {
        guard let forecast else { return }
        let day = forecast.days[dayControl.selectedSegmentIndex]
        placeLabel.text = [forecast.place.name, forecast.place.country].compactMap(\.self).joined(separator: ", ")

        var style = Date.FormatStyle(date: .complete, time: .omitted)
        style.timeZone = forecast.timeZone
        dateLabel.text = day.date.formatted(style)

        symbolView.image = UIImage(systemName: day.condition.symbol)
        symbolView.preferredSymbolConfiguration = .init(pointSize: 80).applying(
            UIImage.SymbolConfiguration(paletteColors: day.condition.colors)
        )
        conditionLabel.text = day.condition.text
        temperatureLabel.text = format(day.mean)
        rangeLabel.text = "Min \(format(day.min)), max \(format(day.max))"
    }

    private func showError(_ error: Error) {
        let alert = UIAlertController(title: "No weather", message: error.localizedDescription, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    private func format(_ temperature: Double) -> String {
        Measurement(value: temperature, unit: UnitTemperature.celsius).formatted(
            .measurement(width: .abbreviated, usage: .asProvided, numberFormatStyle: .number.precision(.fractionLength(0)))
        )
    }

    // MARK: - Views

    private func layOutViews() {
        cityField.placeholder = "City"
        cityField.borderStyle = .roundedRect
        cityField.clearButtonMode = .whileEditing
        cityField.returnKeyType = .search
        cityField.autocorrectionType = .no
        cityField.textContentType = .addressCity
        cityField.delegate = self

        dayControl.selectedSegmentIndex = 0
        dayControl.addAction(UIAction { [weak self] _ in self?.showWeather() }, for: .valueChanged)

        placeLabel.font = .preferredFont(forTextStyle: .title2)
        dateLabel.font = .preferredFont(forTextStyle: .subheadline)
        dateLabel.textColor = .secondaryLabel
        conditionLabel.font = .preferredFont(forTextStyle: .headline)
        temperatureLabel.font = .systemFont(ofSize: 64, weight: .thin)
        rangeLabel.font = .preferredFont(forTextStyle: .body)
        let labels = [placeLabel, dateLabel, conditionLabel, temperatureLabel, rangeLabel]
        for label in labels {
            label.textAlignment = .center
            label.numberOfLines = 0
        }

        symbolView.contentMode = .scaleAspectFit

        let stack = UIStackView(arrangedSubviews: [
            cityField, dayControl, placeLabel, dateLabel, symbolView, conditionLabel, temperatureLabel, rangeLabel,
        ])
        stack.axis = .vertical
        stack.spacing = 12
        stack.setCustomSpacing(32, after: dayControl)
        stack.setCustomSpacing(24, after: dateLabel)
        stack.translatesAutoresizingMaskIntoConstraints = false

        let scrollView = UIScrollView()
        scrollView.keyboardDismissMode = .onDrag
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stack)
        view.addSubview(scrollView)

        let content = scrollView.contentLayoutGuide
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor),
            stack.topAnchor.constraint(equalTo: content.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -24),
            stack.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -16),
            stack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -48),
        ])
    }
}
