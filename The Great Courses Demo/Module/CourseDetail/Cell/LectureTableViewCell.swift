//
//  LectureTableViewCell.swift
//  The Great Courses Demo
//
//  Created by Sumit Gosai on 06/10/25.
//

import UIKit

class LectureTableViewCell: UITableViewCell {
    
    private let lectureNumberLabel = UILabel()
    private let titleLabel = UILabel()
    private let descriptionLabel = UILabel()
//    private let durationLabel = UILabel()
    private let playIconImageView = UIImageView()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .systemGray6
        layer.cornerRadius = 8
        clipsToBounds = true
        
        lectureNumberLabel.font = .systemFont(ofSize: 12)
        lectureNumberLabel.textColor = .secondaryLabel
        lectureNumberLabel.translatesAutoresizingMaskIntoConstraints = false
        
        titleLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        titleLabel.numberOfLines = 0
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        descriptionLabel.font = .systemFont(ofSize: 12)
        descriptionLabel.textColor = .secondaryLabel
        descriptionLabel.numberOfLines = 2
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        
//        durationLabel.font = .systemFont(ofSize: 12)
//        durationLabel.textColor = .secondaryLabel
//        durationLabel.textAlignment = .right
//        durationLabel.translatesAutoresizingMaskIntoConstraints = false
        
        playIconImageView.image = UIImage(systemName: "play.circle.fill")
        playIconImageView.tintColor = .systemBlue
        playIconImageView.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(lectureNumberLabel)
        contentView.addSubview(titleLabel)
        contentView.addSubview(descriptionLabel)
        contentView.addSubview(playIconImageView)
//        contentView.addSubview(durationLabel)
        
        
        NSLayoutConstraint.activate([
            lectureNumberLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            lectureNumberLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            lectureNumberLabel.trailingAnchor.constraint(lessThanOrEqualTo: playIconImageView.leadingAnchor, constant: -8),
            
            titleLabel.topAnchor.constraint(equalTo: lectureNumberLabel.bottomAnchor, constant: 4),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: playIconImageView.leadingAnchor, constant: -8),
            
            descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            descriptionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            descriptionLabel.trailingAnchor.constraint(lessThanOrEqualTo: playIconImageView.leadingAnchor, constant: -8),
            descriptionLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            
            playIconImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            playIconImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            playIconImageView.widthAnchor.constraint(equalToConstant: 30),
            playIconImageView.heightAnchor.constraint(equalToConstant: 30),
            
//            durationLabel.bottomAnchor.constraint(equalTo: playIconImageView.bottomAnchor),
//            durationLabel.trailingAnchor.constraint(equalTo: playIconImageView.trailingAnchor),
//            durationLabel.leadingAnchor.constraint(greaterThanOrEqualTo: playIconImageView.leadingAnchor)
        ])
    }
    
    func configure(with lecture: Lecture) {
        lectureNumberLabel.text = "Lecture \(lecture.lectureNumber ?? 0)"
        titleLabel.text = lecture.lectureName
        descriptionLabel.text = lecture.lectureDescription
        // durationLabel.text = lecture.timeInMinutes
    }
}

