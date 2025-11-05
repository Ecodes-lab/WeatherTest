//
//  HomeViewController.swift
//  WeatherTest
//

import UIKit
import Combine

class HomeViewController: UIViewController {
    @IBOutlet weak var cityNameTextField: UITextField!
    @IBOutlet weak var getWeatherButton: UIButton!
    @IBOutlet weak var saveFavoriteButton: UIButton!
    @IBOutlet weak var errorLabel: UILabel!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    
    private var viewModel: HomeViewModel!
    private var cancellables = Set<AnyCancellable>()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        viewModel = DependencyContainer.shared.makeHomeViewModel()
        setupUI()
        bindViewModel()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: true)
        title = "Weather"
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        viewModel.loadFavoriteCity()
    }
    
    private func setupUI() {
        cityNameTextField.placeholder = "Enter city name"
        cityNameTextField.delegate = self
        cityNameTextField.returnKeyType = .search
        
        getWeatherButton.setTitle("Get Weather", for: .normal)
        getWeatherButton.layer.cornerRadius = 8
        
        saveFavoriteButton.setTitle("Save as Favorite", for: .normal)
        saveFavoriteButton.layer.cornerRadius = 8
        
        errorLabel.isHidden = true
        activityIndicator.hidesWhenStopped = true
        activityIndicator.stopAnimating()
    }
    
    private func bindViewModel() {
        viewModel.$cityName
            .receive(on: DispatchQueue.main)
            .sink { [weak self] cityName in
                self?.cityNameTextField.text = cityName
            }
            .store(in: &cancellables)
        
        viewModel.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                if isLoading {
                    self?.activityIndicator.startAnimating()
                    self?.getWeatherButton.isEnabled = false
                } else {
                    self?.activityIndicator.stopAnimating()
                    self?.getWeatherButton.isEnabled = true
                }
            }
            .store(in: &cancellables)
        
        viewModel.$errorMessage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] errorMessage in
                if let errorMessage = errorMessage {
                    self?.errorLabel.text = errorMessage
                    self?.errorLabel.isHidden = false
                } else {
                    self?.errorLabel.isHidden = true
                }
            }
            .store(in: &cancellables)
        
        viewModel.$weather
            .compactMap { $0 }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] weather in
                self?.navigateToWeatherDetail(weather: weather)
            }
            .store(in: &cancellables)
    }
    
    @IBAction func getWeatherTapped(_ sender: UIButton) {
        viewModel.cityName = cityNameTextField.text ?? ""
        view.endEditing(true)
        
        Task {
            await viewModel.fetchWeather()
        }
    }
    
    @IBAction func saveFavoriteTapped(_ sender: UIButton) {
        viewModel.cityName = cityNameTextField.text ?? ""
        viewModel.saveFavoriteCity()
        
        let alert = UIAlertController(
            title: "Success",
            message: "City saved as favorite!",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    private func navigateToWeatherDetail(weather: Weather) {
        performSegue(withIdentifier: "showWeatherDetail", sender: weather)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showWeatherDetail",
           let weather = sender as? Weather,
           let destination = segue.destination as? WeatherDetailViewController {
            destination.weather = weather
        }
    }
}

extension HomeViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        viewModel.cityName = textField.text ?? ""
        view.endEditing(true)
        
        Task {
            await viewModel.fetchWeather()
        }
        
        return true
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        viewModel.errorMessage = nil
    }
}

