import SwiftUI

struct SelectionHUDView: View {
    let characterName: String
    let scaleFactor: Float
    var onResetScale: () -> Void
    var onRotate180: () -> Void
    var onSwapModel: () -> Void
    var onDelete: () -> Void
    var onDeselect: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(characterName)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                Text(String(format: "%.2fx", scaleFactor))
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.cyan)
            }

            Spacer()

            Button(action: onSwapModel) {
                Image(systemName: "arrow.left.arrow.right")
                    .font(.system(size: 12, weight: .bold))
                    .padding(6)
                    .background(Color.white.opacity(0.2))
                    .clipShape(Circle())
                    .foregroundColor(.white)
            }

            Button(action: onResetScale) {
                Text("1.0x")
                    .font(.system(size: 11, weight: .bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(6)
                    .foregroundColor(.white)
            }

            Button(action: onRotate180) {
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.system(size: 13, weight: .bold))
                    .padding(6)
                    .background(Color.white.opacity(0.2))
                    .clipShape(Circle())
                    .foregroundColor(.white)
            }

            Button(action: onDelete) {
                Image(systemName: "trash.fill")
                    .font(.system(size: 13, weight: .bold))
                    .padding(6)
                    .background(Color.red.opacity(0.8))
                    .clipShape(Circle())
                    .foregroundColor(.white)
            }

            Button(action: onDeselect) {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .bold))
                    .padding(6)
                    .background(Color.white.opacity(0.2))
                    .clipShape(Circle())
                    .foregroundColor(.white)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.black.opacity(0.75))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.yellow.opacity(0.6), lineWidth: 1.5)
                )
        )
        .padding(.horizontal, 20)
    }
}

struct ZoomControlSideBarView: View {
    let currentScale: Float
    var onZoomIn: () -> Void
    var onZoomOut: () -> Void
    var onResetScale: () -> Void
    var onRotate180: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            Button(action: onZoomIn) {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 38, height: 38)
                    .background(Color.black.opacity(0.7))
                    .clipShape(Circle())
            }

            Button(action: onResetScale) {
                Text(String(format: "%.1fx", currentScale))
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.yellow)
                    .frame(width: 38, height: 28)
                    .background(Color.black.opacity(0.7))
                    .cornerRadius(8)
            }

            Button(action: onZoomOut) {
                Image(systemName: "minus")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 38, height: 38)
                    .background(Color.black.opacity(0.7))
                    .clipShape(Circle())
            }

            Button(action: onRotate180) {
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 38, height: 38)
                    .background(Color.black.opacity(0.7))
                    .clipShape(Circle())
            }
        }
        .padding(6)
        .background(Color.black.opacity(0.35))
        .cornerRadius(24)
        .padding(.trailing, 12)
    }
}
