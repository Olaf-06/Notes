//
//  CellView.swift
//  Notes
//
//  Created by Anton Loginov on 02.04.2026.
//

import UIKit

class CellView : UITableViewCell {
    
    var id: String?
    
    static let reuseId = "CellViewID"
    
    var onButtonTab: ((String?, Bool) -> Void)?
    
    private var checkbox = {
        
        let colorActive = UIColor(named: "CheckboxActive") ?? .systemYellow
        let colorInactive = UIColor(named: "CheckboxInactive") ?? .systemGray
        
        let imageActive = UIImage(systemName: "checkmark.circle")?
            .withTintColor(colorActive, renderingMode: .alwaysOriginal)
        let imageInactive = UIImage(systemName: "circle")?
            .withTintColor(colorInactive, renderingMode: .alwaysOriginal)
        
        $0.setImage(imageInactive, for: .normal)
        $0.setImage(imageActive, for: .selected)
        $0.addTarget(CellView.self, action: #selector(toggleCheckbox(_:)), for: .touchUpInside)
        return $0
    }(UIButton(type: .system))
    
    private lazy var titleLabel = createLabel(textColor: .white, fontSize: 16)
    
    private lazy var descriptionLabel = createLabel(textColor: .white, numbersOfLines: 2, fontSize: 12)
    
    private lazy var dateLabel = createLabel(textColor: .gray, numbersOfLines: 1, fontSize: 12)
    
    private func createLabel(textColor: UIColor, numbersOfLines: Int = 1, fontSize: CGFloat) -> UILabel {
        {
            $0.translatesAutoresizingMaskIntoConstraints = false
            $0.textColor = textColor
            $0.numberOfLines = numbersOfLines
            $0.textAlignment = .natural
            $0.font = UIFont.systemFont(ofSize: fontSize)
            return $0
        }(UILabel())
    }
    
    @objc func toggleCheckbox(_ sender: UIButton) {
        sender.isSelected.toggle()
        
        onButtonTab?(id, sender.isSelected)
    }
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
    
        contentView.addSubview(checkbox)
        contentView.addSubview(titleLabel)
        contentView.addSubview(descriptionLabel)
        contentView.addSubview(dateLabel)
        
        setupConstraints()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setupCell(note: Note) {
        checkbox.isSelected = note.completed
        titleLabel.text = note.title
        descriptionLabel.text = note.descriptin
        id = note.id?.uuidString
        
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"
        dateLabel.text = formatter.string(from: note.date ?? Date())
    }
    
    func setupConstraints() {
        NSLayoutConstraint.activate([
            checkbox.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            checkbox.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            
            titleLabel.leadingAnchor.constraint(equalTo: checkbox.leadingAnchor, constant: 8),
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: 24),
            
            descriptionLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            descriptionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: 24),
            
            dateLabel.leadingAnchor.constraint(equalTo: descriptionLabel.leadingAnchor),
            dateLabel.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 8),
            dateLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: 24),
            dateLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: 16)
        ])
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        onButtonTab = nil
    }
}

extension UILabel {
    
    func strikeThrough(isStrikeThrough: Bool) {
        guard let text = self.text else { return }
        
        if isStrikeThrough {
            let attributedText = NSMutableAttributedString(string: text)
            
            attributedText.addAttribute(.strikethroughStyle,
                                        value: NSUnderlineStyle.single.rawValue,
                                        range: NSRange(location: 0, length: attributedText.length))
            
            self.attributedText = attributedText
        } else {
            self.attributedText = nil
            self.text = text
        }
    }
    
}
