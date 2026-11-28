import SwiftUI
import AVFoundation
import Vision
import UIKit
import ImageIO

struct OCRDateScanner: UIViewControllerRepresentable {
    @Binding var recognizedText: String
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> OCRCameraViewController {
        let vc = OCRCameraViewController()
        vc.onTextRecognized = { text in
            recognizedText = text
            dismiss()
        }
        vc.onCancel = { dismiss() }
        return vc
    }

    func updateUIViewController(_ uiViewController: OCRCameraViewController, context: Context) {}
}

final class OCRCameraViewController: UIViewController, AVCapturePhotoCaptureDelegate {
    var onTextRecognized: ((String) -> Void)?
    var onCancel: (() -> Void)?

    private let session = AVCaptureSession()
    private let photoOutput = AVCapturePhotoOutput()
    private var previewLayer: AVCaptureVideoPreviewLayer!

    private let shutterButton = UIButton(type: .system)
    private let closeButton = UIButton(type: .system)
    private let titleLabel = UILabel()
    private let instructionView = UIView()
    private let instructionLabel = UILabel()
    private let activity = UIActivityIndicatorView(style: .large)

    private var isConfigured = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        setupUI()
        requestCameraPermission()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.bounds
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if session.isRunning {
            DispatchQueue.global(qos: .userInitiated).async { self.session.stopRunning() }
        }
    }

    private func setupUI() {
        previewLayer = AVCaptureVideoPreviewLayer(session: session)
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.insertSublayer(previewLayer, at: 0)

        titleLabel.text = "賞味期限を撮影"
        titleLabel.textColor = .white
        titleLabel.font = .boldSystemFont(ofSize: 20)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)

        closeButton.setTitle("閉じる", for: .normal)
        closeButton.setTitleColor(.systemOrange, for: .normal)
        closeButton.backgroundColor = UIColor.black.withAlphaComponent(0.55)
        closeButton.layer.cornerRadius = 22
        closeButton.contentEdgeInsets = UIEdgeInsets(top: 10, left: 18, bottom: 10, right: 18)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.addTarget(self, action: #selector(cancelCamera), for: .touchUpInside)
        view.addSubview(closeButton)

        instructionView.backgroundColor = UIColor.black.withAlphaComponent(0.68)
        instructionView.layer.cornerRadius = 16
        instructionView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(instructionView)

        instructionLabel.text = "賞味期限を枠内に入れてください\n例: 2027.07.03 / 2027年7月3日"
        instructionLabel.textColor = .white
        instructionLabel.font = .systemFont(ofSize: 15)
        instructionLabel.numberOfLines = 0
        instructionLabel.textAlignment = .center
        instructionLabel.translatesAutoresizingMaskIntoConstraints = false
        instructionView.addSubview(instructionLabel)

        let target = UIView()
        target.layer.borderWidth = 2
        target.layer.borderColor = UIColor.systemBlue.cgColor
        target.layer.cornerRadius = 12
        target.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(target)

        shutterButton.backgroundColor = .white
        shutterButton.layer.cornerRadius = 34
        shutterButton.layer.borderWidth = 5
        shutterButton.layer.borderColor = UIColor(white: 0.75, alpha: 1).cgColor
        shutterButton.translatesAutoresizingMaskIntoConstraints = false
        shutterButton.addTarget(self, action: #selector(takePhoto), for: .touchUpInside)
        view.addSubview(shutterButton)

        activity.color = .white
        activity.hidesWhenStopped = true
        activity.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(activity)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            closeButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            closeButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),

            target.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            target.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -70),
            target.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.78),
            target.heightAnchor.constraint(equalToConstant: 130),

            instructionView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            instructionView.bottomAnchor.constraint(equalTo: shutterButton.topAnchor, constant: -22),
            instructionView.widthAnchor.constraint(lessThanOrEqualTo: view.widthAnchor, constant: -40),

            instructionLabel.topAnchor.constraint(equalTo: instructionView.topAnchor, constant: 14),
            instructionLabel.bottomAnchor.constraint(equalTo: instructionView.bottomAnchor, constant: -14),
            instructionLabel.leadingAnchor.constraint(equalTo: instructionView.leadingAnchor, constant: 20),
            instructionLabel.trailingAnchor.constraint(equalTo: instructionView.trailingAnchor, constant: -20),

            shutterButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            shutterButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            shutterButton.widthAnchor.constraint(equalToConstant: 68),
            shutterButton.heightAnchor.constraint(equalToConstant: 68),

            activity.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activity.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func requestCameraPermission() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            configureCamera()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    if granted { self?.configureCamera() } else { self?.showPermissionAlert() }
                }
            }
        default:
            showPermissionAlert()
        }
    }

    private func showPermissionAlert() {
        let alert = UIAlertController(
            title: "カメラを使用できません",
            message: "設定からカメラへのアクセスを許可してください。",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "閉じる", style: .cancel) { [weak self] _ in
            self?.onCancel?()
        })
        present(alert, animated: true)
    }

    private func configureCamera() {
        guard !isConfigured else { return }

        session.beginConfiguration()
        session.sessionPreset = .photo

        guard let camera = AVCaptureDevice.default(
            .builtInWideAngleCamera, for: .video, position: .back
        ) else {
            session.commitConfiguration()
            return
        }

        do {
            let input = try AVCaptureDeviceInput(device: camera)
            if session.canAddInput(input) { session.addInput(input) }
            if session.canAddOutput(photoOutput) {
                session.addOutput(photoOutput)
                photoOutput.isHighResolutionCaptureEnabled = true
            }
            session.commitConfiguration()
            isConfigured = true

            DispatchQueue.global(qos: .userInitiated).async {
                self.session.startRunning()
            }
        } catch {
            session.commitConfiguration()
            print("Camera setup error: \(error.localizedDescription)")
        }
    }

    @objc private func takePhoto() {
        guard !activity.isAnimating else { return }

        shutterButton.isEnabled = false
        activity.startAnimating()

        let settings = AVCapturePhotoSettings()
        settings.flashMode = .off

        photoOutput.capturePhoto(with: settings, delegate: self)
    }

    func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: Error?
    ) {
        if let error {
            print("Photo error: \(error.localizedDescription)")
            finishCapture()
            return
        }

        guard let data = photo.fileDataRepresentation(),
              let image = UIImage(data: data),
              let cgImage = image.cgImage else {
            finishCapture()
            return
        }

        recognizeText(in: cgImage, orientation: image.cgImageOrientation)
    }

    private func recognizeText(in cgImage: CGImage, orientation: CGImagePropertyOrientation) {
        let request = VNRecognizeTextRequest { [weak self] request, error in
            guard let self else { return }

            if let error {
                print("OCR error: \(error.localizedDescription)")
                self.finishCapture()
                return
            }

            let observations = request.results as? [VNRecognizedTextObservation] ?? []
            let texts = observations.compactMap { $0.topCandidates(1).first?.string }
            let result = texts.joined(separator: "\n")

            print("📸 OCR Result:\n\(result)")

            DispatchQueue.main.async {
                self.activity.stopAnimating()
                self.shutterButton.isEnabled = true
                self.onTextRecognized?(result)
            }
        }

        request.recognitionLanguages = ["ja-JP", "en-US"]
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        request.minimumTextHeight = 0.008

        let handler = VNImageRequestHandler(
            cgImage: cgImage,
            orientation: orientation,
            options: [:]
        )

        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try handler.perform([request])
            } catch {
                print("Vision error: \(error.localizedDescription)")
                self.finishCapture()
            }
        }
    }

    private func finishCapture() {
        DispatchQueue.main.async {
            self.activity.stopAnimating()
            self.shutterButton.isEnabled = true
        }
    }

    @objc private func cancelCamera() {
        if session.isRunning {
            DispatchQueue.global(qos: .userInitiated).async { self.session.stopRunning() }
        }
        onCancel?()
    }
}

private extension UIImage {
    var cgImageOrientation: CGImagePropertyOrientation {
        switch imageOrientation {
        case .up: return .up
        case .upMirrored: return .upMirrored
        case .down: return .down
        case .downMirrored: return .downMirrored
        case .left: return .left
        case .leftMirrored: return .leftMirrored
        case .right: return .right
        case .rightMirrored: return .rightMirrored
        @unknown default: return .up
        }
    }
}
