//
//  SearchTextCollectionViewCell.swift
//  Pexels
//
//  Created by Altynbek Kenzhe on 06.03.2026.
//

import UIKit

protocol searchTextCollectionViewCellDelegate: AnyObject {
    func didTapRemoveButton(cell: SearchTextCollectionViewCell)
}

class SearchTextCollectionViewCell: UICollectionViewCell {
    
    static let identifier: String = "SearchTextCollectionViewCell"
    
    weak var delegate: searchTextCollectionViewCellDelegate?
    
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var xbutton: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = UIColor.lightGray.cgColor
        cardView.layer.cornerRadius = 10
        
        xbutton.isUserInteractionEnabled = true
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(xButtonTapped))
        xbutton.addGestureRecognizer(tapGesture)
    }
    
    func set(title: String) {
        titleLabel.text = title
    }
    
    @objc
    private func xButtonTapped() {
        
        UIView.animate(
            withDuration: 0.1,
            animations: {
                self.xbutton.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
            },
            completion: { _ in
                UIView.animate(withDuration: 0.1) {
                    self.xbutton.transform = .identity
                } completion: { _ in
                    self.delegate?.didTapRemoveButton(cell: self)
                }
            }
        )
        
    }
    
}
