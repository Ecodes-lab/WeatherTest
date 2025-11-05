//
//  WeatherDetailViewController.swift
//  WeatherTest
//

import UIKit

class WeatherDetailViewController: UIViewController {
    @IBOutlet weak var cityNameLabel: UILabel!
    @IBOutlet weak var weatherIconImageView: UIImageView!
    @IBOutlet weak var temperatureLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var humidityLabel: UILabel!
    @IBOutlet weak var windSpeedLabel: UILabel!
    
    var weather: Weather?
    private var viewModel: WeatherDetailViewModel?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        
        if let weather = weather {
            viewModel = DependencyContainer.shared.makeWeatherDetailViewModel(weather: weather)
            updateUI()
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        title = "Weather Details"
    }
    
    private func setupUI() {
        cityNameLabel.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        temperatureLabel.font = UIFont.systemFont(ofSize: 48, weight: .bold)
        descriptionLabel.font = UIFont.systemFont(ofSize: 20, weight: .medium)
        
        weatherIconImageView.contentMode = .scaleAspectFit
        weatherIconImageView.tintColor = .systemBlue
    }
    
    private func updateUI() {
        guard let viewModel = viewModel else { return }
        
        cityNameLabel.text = viewModel.cityNameText
        temperatureLabel.text = viewModel.temperatureText
        descriptionLabel.text = viewModel.descriptionText
        humidityLabel.text = viewModel.humidityText
        windSpeedLabel.text = viewModel.windSpeedText
        
        if #available(iOS 13.0, *) {
            weatherIconImageView.image = UIImage(systemName: viewModel.iconName)
        }
    }
}

