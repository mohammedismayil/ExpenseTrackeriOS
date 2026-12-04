//
//  ImageFeedWithGCD.swift
//  ExpenseTracker
//
//  Created by Mohammed Ismayil on 04/12/26.
//
import UIKit
import SwiftUI

struct ImageFeedWithGCDView: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> ImageFeedWithGCDViewController {
        ImageFeedWithGCDViewController()
    }
    
    func updateUIViewController(_ uiViewController: ImageFeedWithGCDViewController,
                                   context: Context) {
           // Nothing to update for now
       }
}

final class ImageFeedWithGCDViewController: UIViewController {

    private let tableView: UITableView = {
        let view = UITableView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.rowHeight = 120
        return view
    }()

    private let urls: [URL] = (0..<100).compactMap {
        URL(string: "https://picsum.photos/id/\($0)/600/400")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.addSubview(tableView)

        tableView.register(ImageFeedWithGCDCell.self,
                           forCellReuseIdentifier: ImageFeedWithGCDCell.reuseID)

        NSLayoutConstraint.activate([
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        tableView.delegate = self
        tableView.dataSource = self
    }
}

extension ImageFeedWithGCDViewController: UITableViewDelegate, UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        urls.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: ImageFeedWithGCDCell.reuseID,
            for: indexPath
        ) as! ImageFeedWithGCDCell
        
        let url = urls[indexPath.row]
        cell.currentURL = url
        cell.photoView.image = nil
        cell.configure(title: "Image #\(indexPath.row)")
        cell.imageTask = ImageFeedService.shared.fetch(url: url, completion: { [weak cell] image in
            guard let cell, cell.currentURL == url else { return }
                cell.photoView.image = image
        })
        

        return cell
    }
}

final class ImageFeedWithGCDCell: UITableViewCell {

    static let reuseID = "ImageFeedWithGCDCell"

    var currentURL: URL?

    let photoView: UIImageView = {
        let view = UIImageView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.contentMode = .scaleAspectFill
        view.clipsToBounds = true
        return view
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    var imageTask: URLSessionTask?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(photoView)
        contentView.addSubview(titleLabel)

        NSLayoutConstraint.activate([
            photoView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            photoView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            photoView.widthAnchor.constraint(equalToConstant: 120),
            photoView.heightAnchor.constraint(equalToConstant: 80),

            titleLabel.leadingAnchor.constraint(equalTo: photoView.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(title: String) {
        titleLabel.text = title
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        imageTask?.cancel()
        imageTask = nil
        photoView.image = nil
        currentURL = nil
    }
}
