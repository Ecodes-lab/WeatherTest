//
//  SplashViewController.swift
//  WeatherTest
//

import UIKit

class SplashViewController: UIViewController {
    private let navigationDelay: TimeInterval = 2.0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupSplashScreen()
        scheduleNavigation()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: false)
    }
    
    private func setupSplashScreen() {
        view.backgroundColor = UIColor.systemBlue
        
        let titleLabel = UILabel()
        titleLabel.text = "Weather App"
        titleLabel.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func scheduleNavigation() {
        Task {
            try? await Task.sleep(nanoseconds: UInt64(navigationDelay * 1_000_000_000))
            await MainActor.run {
                navigateToHome()
            }
        }
    }
    
    private func navigateToHome() {
        performSegue(withIdentifier: "showHome", sender: nil)
    }
}

