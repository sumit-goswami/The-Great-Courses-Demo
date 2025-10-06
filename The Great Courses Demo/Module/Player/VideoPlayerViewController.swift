//
//  VideoPlayerViewController.swift
//  The Great Courses Demo
//
//  Created by Sumit Gosai on 06/10/25.
//

import UIKit
import AVKit
import AVFoundation

class VideoPlayerViewController: UIViewController {
    
    private let lecture: Lecture
    private var player: AVPlayer?
    private var playerViewController: AVPlayerViewController?
    
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let playerContainerView = UIView()
    private let titleLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let lectureInfoLabel = UILabel()
    
    init(lecture: Lecture) {
        self.lecture = lecture
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupPlayer()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        player?.pause()
    }
    
    private func setupUI() {
        title = "Video Player"
        view.backgroundColor = .systemBackground
        
        // Scroll view setup
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        
        // Player container
        playerContainerView.backgroundColor = .black
        playerContainerView.translatesAutoresizingMaskIntoConstraints = false
        
        // Title
        titleLabel.text = lecture.lectureName
        titleLabel.font = .systemFont(ofSize: 20, weight: .bold)
        titleLabel.numberOfLines = 0
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Description
        descriptionLabel.text = lecture.lectureDescription
        descriptionLabel.font = .systemFont(ofSize: 16)
        descriptionLabel.numberOfLines = 0
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Lecture info
        lectureInfoLabel.text = "Lecture \(lecture.lectureNumber ?? 0) • Duration: \(lecture.timeInMinutes ?? "")"
        lectureInfoLabel.font = .systemFont(ofSize: 14)
        lectureInfoLabel.textColor = .secondaryLabel
        lectureInfoLabel.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(playerContainerView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(descriptionLabel)
        contentView.addSubview(lectureInfoLabel)
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Scroll view
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // Content view
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Player container
            playerContainerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            playerContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            playerContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            playerContainerView.heightAnchor.constraint(equalToConstant: 250),
            
            // Title
            titleLabel.topAnchor.constraint(equalTo: playerContainerView.bottomAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // Description
            descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            descriptionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            descriptionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // Lecture info
            lectureInfoLabel.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 16),
            lectureInfoLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            lectureInfoLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            lectureInfoLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
        ])
    }
    
    private func setupPlayer() {
        
        guard let url = lecture.videoURL else { return }
        
        player = AVPlayer(url: url)
        playerViewController = AVPlayerViewController()
        playerViewController?.player = player
        playerViewController?.showsPlaybackControls = true
        
        if let playerVC = playerViewController {
            addChild(playerVC)
            playerContainerView.addSubview(playerVC.view)
            playerVC.view.frame = playerContainerView.bounds
            playerVC.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            playerVC.didMove(toParent: self)
        }
    }
}

