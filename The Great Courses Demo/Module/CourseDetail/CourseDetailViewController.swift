//
//  CourseDetailViewController.swift
//  The Great Courses Demo
//
//  Created by Sumit Gosai on 06/10/25.
//

import UIKit

class CourseDetailViewController: UIViewController {
    
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let courseImageView = UIImageView()
    private let titleLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let courseDescriptionLabel = UILabel()
    private let lecturesHeaderLabel = UILabel()
    private let lecturesTableView = UITableView()
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    
    private let course: CourseItem
    private let viewModel = CourseDetailViewModel()
    private var tableViewHeightConstraint: NSLayoutConstraint!
    
    init(course: CourseItem) {
        self.course = course
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupViewModel()
        loadCourseImage()
        viewModel.loadCourseDetails()
    }
    
    private func setupUI() {
        title = "Course Details"
        view.backgroundColor = .systemBackground
        
        // Scroll view setup
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        
        // Course image
        courseImageView.contentMode = .scaleAspectFill
        courseImageView.clipsToBounds = true
        courseImageView.layer.cornerRadius = 12
        courseImageView.backgroundColor = .systemGray5
        courseImageView.translatesAutoresizingMaskIntoConstraints = false
        
        // Title
        titleLabel.text = course.productName
        titleLabel.font = .systemFont(ofSize: 24, weight: .bold)
        titleLabel.numberOfLines = 0
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Description
        descriptionLabel.text = course.productShortDescription
        descriptionLabel.font = .systemFont(ofSize: 16)
        descriptionLabel.textColor = .secondaryLabel
        descriptionLabel.numberOfLines = 0
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Course description
        courseDescriptionLabel.font = .systemFont(ofSize: 16)
        courseDescriptionLabel.numberOfLines = 0
        courseDescriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Lectures header
        lecturesHeaderLabel.text = "Lectures"
        lecturesHeaderLabel.font = .systemFont(ofSize: 20, weight: .semibold)
        lecturesHeaderLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Lectures table view
        lecturesTableView.delegate = self
        lecturesTableView.dataSource = self
        lecturesTableView.register(LectureTableViewCell.self, forCellReuseIdentifier: "LectureCell")
        lecturesTableView.isScrollEnabled = false
        lecturesTableView.translatesAutoresizingMaskIntoConstraints = false
        
        // Activity indicator
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.hidesWhenStopped = true
        
        // Add subviews
        contentView.addSubview(courseImageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(descriptionLabel)
        contentView.addSubview(courseDescriptionLabel)
        contentView.addSubview(lecturesHeaderLabel)
        contentView.addSubview(lecturesTableView)
        view.addSubview(activityIndicator)
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        tableViewHeightConstraint = lecturesTableView.heightAnchor.constraint(equalToConstant: 0)
        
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
            
            // Course image
            courseImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            courseImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            courseImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            courseImageView.heightAnchor.constraint(equalToConstant: 250),
            
            // Title
            titleLabel.topAnchor.constraint(equalTo: courseImageView.bottomAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // Description
            descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            descriptionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            descriptionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // Course description
            courseDescriptionLabel.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 16),
            courseDescriptionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            courseDescriptionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // Lectures header
            lecturesHeaderLabel.topAnchor.constraint(equalTo: courseDescriptionLabel.bottomAnchor, constant: 24),
            lecturesHeaderLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            lecturesHeaderLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // Lectures table view
            lecturesTableView.topAnchor.constraint(equalTo: lecturesHeaderLabel.bottomAnchor, constant: 8),
            lecturesTableView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            lecturesTableView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            tableViewHeightConstraint,
            lecturesTableView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16),
            
            // Activity indicator
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func setupViewModel() {
        viewModel.delegate = self
    }
    
    private func loadCourseImage() {
        courseImageView.loadImage(from: course.imageUrl)
    }
    
    private func updateTableViewHeight() {
        DispatchQueue.main.async {
            self.lecturesTableView.layoutIfNeeded()
            self.tableViewHeightConstraint.constant = self.lecturesTableView.contentSize.height
        }
    }
}

extension CourseDetailViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.courseDetail?.lectures.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "LectureCell", for: indexPath) as! LectureTableViewCell
        if let lecture = viewModel.courseDetail?.lectures[indexPath.row] {
            cell.configure(with: lecture)
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        if let lecture = viewModel.courseDetail?.lectures[indexPath.row] {
            let videoPlayerVC = VideoPlayerViewController(lecture: lecture)
            navigationController?.pushViewController(videoPlayerVC, animated: true)
        }
    }
}

extension CourseDetailViewController: CourseDetailViewModelDelegate {
    func courseDetailDidLoad() {
        courseDescriptionLabel.text = viewModel.courseDetail?.description
        lecturesTableView.reloadData()
        updateTableViewHeight()
    }
    
    func courseDetailDidFailToLoad(with error: String) {
        let alert = UIAlertController(title: "Error", message: error, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Retry", style: .default) { _ in
            self.viewModel.loadCourseDetails()
        })
        alert.addAction(UIAlertAction(title: "OK", style: .cancel))
        present(alert, animated: true)
    }
    
    func loadingStateDidChange(_ isLoading: Bool) {
        if isLoading {
            activityIndicator.startAnimating()
        } else {
            activityIndicator.stopAnimating()
        }
    }
}
