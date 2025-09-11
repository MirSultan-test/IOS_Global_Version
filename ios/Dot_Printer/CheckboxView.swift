import UIKit

class CheckboxView: UIView {
    private let label = UILabel()
    private let imageView = UIImageView()
    private let tapGestureRecognizer = UITapGestureRecognizer()

    var isChecked: Bool = false {
        didSet {
            updateCheckboxState()
        }
    }

    var text: String? {
        get {
            return label.text
        }
        set {
            label.text = newValue
            label.textColor = UIColor.black
        }
    }

    var onClick: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
    }

    private func setupViews() {
        addSubview(label)
        addSubview(imageView)

        label.translatesAutoresizingMaskIntoConstraints = false
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.isUserInteractionEnabled = true

        imageView.contentMode = .scaleAspectFit
        imageView.addGestureRecognizer(tapGestureRecognizer)

        NSLayoutConstraint.activate([
            imageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            imageView.centerYAnchor.constraint(equalTo: centerYAnchor),
            imageView.widthAnchor.constraint(equalToConstant: 25),
            imageView.heightAnchor.constraint(equalToConstant: 25),

            label.leadingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: 5),
            label.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])

        label.font = UIFont.systemFont(ofSize: 13.0)

        tapGestureRecognizer.addTarget(self, action: #selector(handleTap(_:)))

        updateCheckboxState()
    }

    @objc private func handleTap(_ gestureRecognizer: UITapGestureRecognizer) {
        isChecked.toggle()
        onClick?()
    }

    private func updateCheckboxState() {
        imageView.image = isChecked ? UIImage(named: "Group 258") : UIImage(named: "Ellipse 99")
    }
}
