import SwiftUI

struct SystemCameraCard: View {
    @State private var presentsCamera = false
    @State private var unavailable = false
    let onCapture: (Data) -> Void

    var body: some View {
        CameraLaunchCard(title: "System camera", subtitle: "Use the standard iPhone capture controls", icon: "camera.aperture") {
            if UIImagePickerController.isSourceTypeAvailable(.camera) { presentsCamera = true }
            else { unavailable = true }
        }
        .fullScreenCover(isPresented: $presentsCamera) {
            SystemCameraPicker { data in
                presentsCamera = false
                if let data { onCapture(data) }
            }.ignoresSafeArea()
        }
        .alert("Camera unavailable", isPresented: $unavailable) { Button("OK", role: .cancel) {} }
    }
}

struct SystemCameraPicker: UIViewControllerRepresentable {
    var preferFront = false
    let finish: (Data?) -> Void
    func makeCoordinator() -> Coordinator { Coordinator(finish: finish) }
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        if preferFront && UIImagePickerController.isCameraDeviceAvailable(.front) { picker.cameraDevice = .front }
        picker.delegate = context.coordinator
        return picker
    }
    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let finish: (Data?) -> Void
        init(finish: @escaping (Data?) -> Void) { self.finish = finish }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { finish(nil) }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            finish((info[.originalImage] as? UIImage)?.jpegData(compressionQuality: 0.95))
        }
    }
}
