import SwiftUI
import AppKit
import UniformTypeIdentifiers
import AuraNotchCore

public struct NotchFileShelfToolsTabView: View {
    @ObservedObject public var store: AuraNotchStore
    @State private var isDropTargeted: Bool = false
    @State private var selectedPhotoThemeIndex: Int = 0

    private let photoMoments: [(title: String, subtitle: String, gradient: [Color], symbol: String)] = [
        ("雪山极光之夜", "重温美好时刻 · 保持热爱奔赴山海", [Color(hex: "#0EA5E9"), Color(hex: "#6366F1")], "mountain.2.fill"),
        ("秋日金杏步道", "在忙碌间隙，给心灵留一片旷野", [Color(hex: "#F59E0B"), Color(hex: "#EA580C")], "leaf.fill"),
        ("赛博海湾晚霞", "每一段专注时光，都值得被温柔铭记", [Color(hex: "#EC4899"), Color(hex: "#8B5CF6")], "sun.horizon.fill")
    ]

    public init(store: AuraNotchStore) {
        self.store = store
    }

    public var body: some View {
        if store.isCameraMirrorActive {
            CameraMirrorOverlayView {
                store.isCameraMirrorActive = false
            }
        } else {
            HStack(spacing: 12) {
                // Left: File Shelf & Format Converter / ZIP Archiver
                fileShelfContainer
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                // Right: Utility Mini-Pod (Camera Mirror + Photo Memory Frame)
                utilityPodContainer
                    .frame(width: 215)
            }
        }
    }

    private var fileShelfContainer: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 6) {
                Label("刘海文件暂存箱 (\(store.fileShelfItems.count))", systemImage: "tray.and.arrow.down.fill")
                    .font(.system(size: 11.5, weight: .bold))
                    .foregroundStyle(Color(hex: "#38BDF8"))

                if let banner = store.shelfStatusBanner {
                    Text(banner)
                        .font(.system(size: 9.5, weight: .medium))
                        .foregroundStyle(Color(hex: "#10B981"))
                        .lineLimit(1)
                }

                Spacer()

                Button("添加文件") {
                    openFilePickerForShelf()
                }
                .buttonStyle(.plain)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(Capsule().fill(Color.white.opacity(0.12)))

                Button("打包 ZIP") {
                    store.archiveShelfToZip()
                }
                .buttonStyle(.plain)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(Capsule().fill(Color(hex: "#6366F1").opacity(0.65)))
                .disabled(store.fileShelfItems.isEmpty)

                if !store.fileShelfItems.isEmpty {
                    Button {
                        store.clearFileShelf()
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 10.5))
                            .foregroundStyle(Color(hex: "#EF4444"))
                    }
                    .buttonStyle(.plain)
                    .help("清空暂存箱")
                }
            }

            if store.fileShelfItems.isEmpty {
                // Empty dropzone state
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(
                            isDropTargeted ? Color(hex: "#38BDF8") : Color.white.opacity(0.18),
                            style: StrokeStyle(lineWidth: 1.4, dash: [5, 4])
                        )
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(isDropTargeted ? Color(hex: "#38BDF8").opacity(0.14) : Color.black.opacity(0.28))
                        )

                    VStack(spacing: 6) {
                        Image(systemName: "arrow.down.doc.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(Color(hex: "#38BDF8"))
                        Text("拖拽任意文档、图片或压缩包到此区域暂存中转")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.88))
                        HStack(spacing: 8) {
                            Text("支持拖出至任意应用 · 隔空投送 · 图片格式转换与压缩")
                                .font(.system(size: 9.5))
                                .foregroundStyle(.white.opacity(0.52))
                            Button("生成示例图片测试转换") {
                                createSampleImageInShelf()
                            }
                            .buttonStyle(.plain)
                            .font(.system(size: 9.5, weight: .bold))
                            .foregroundStyle(Color(hex: "#38BDF8"))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2.5)
                            .background(Capsule().fill(Color(hex: "#38BDF8").opacity(0.16)))
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 5) {
                        ForEach(store.fileShelfItems) { item in
                            shelfItemRow(item)
                        }
                    }
                }
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.10), lineWidth: 0.8)
                )
        )
        .onDrop(of: [.fileURL], isTargeted: $isDropTargeted) { providers in
            handleDroppedProviders(providers)
            return true
        }
    }

    private func shelfItemRow(_ item: FileShelfItem) -> some View {
        HStack(spacing: 8) {
            Image(nsImage: NSWorkspace.shared.icon(forFile: item.filePath))
                .resizable()
                .frame(width: 24, height: 24)

            VStack(alignment: .leading, spacing: 1) {
                Text(item.fileName)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.92))
                    .lineLimit(1)
                Text("\(item.isDirectory ? "文件夹" : item.fileExtension.uppercased()) · \(item.formattedSize)")
                    .font(.system(size: 9.5))
                    .foregroundStyle(.white.opacity(0.55))
            }

            Spacer()

            if item.isImage {
                Menu {
                    ForEach(ImageConvertFormat.allCases) { fmt in
                        Button("转换为 \(fmt.rawValue)") {
                            store.convertShelfImage(item, to: fmt)
                        }
                    }
                } label: {
                    Text("格式转换/压缩")
                        .font(.system(size: 9.5, weight: .bold))
                        .foregroundStyle(Color(hex: "#10B981"))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2.5)
                        .background(Capsule().fill(Color(hex: "#10B981").opacity(0.18)))
                }
                .menuStyle(.borderlessButton)
                .fixedSize()
            }

            Button {
                NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: item.filePath)])
            } label: {
                Image(systemName: "folder")
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.75))
            }
            .buttonStyle(.plain)
            .help("在访达中显示")

            Button {
                NSWorkspace.shared.open(URL(fileURLWithPath: item.filePath))
            } label: {
                Image(systemName: "eye")
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.75))
            }
            .buttonStyle(.plain)
            .help("打开预览")

            Button {
                store.removeShelfItem(item.id)
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 11.5))
                    .foregroundStyle(.white.opacity(0.45))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .background(RoundedRectangle(cornerRadius: 8).fill(Color.white.opacity(0.05)))
        .onDrag {
            NSItemProvider(object: URL(fileURLWithPath: item.filePath) as NSURL)
        }
    }

    private var utilityPodContainer: some View {
        let moment = photoMoments[selectedPhotoThemeIndex % photoMoments.count]

        return VStack(spacing: 8) {
            // 1. Camera Vanity Mirror Trigger Button
            Button {
                store.isCameraMirrorActive = true
            } label: {
                HStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .fill(Color(hex: "#EC4899").opacity(0.25))
                            .frame(width: 30, height: 30)
                        Image(systemName: "camera.aperture")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Color(hex: "#EC4899"))
                    }
                    VStack(alignment: .leading, spacing: 1) {
                        Text("前置摄像头美妆镜")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white)
                        Text("环形柔光补光 · 一键开启")
                            .font(.system(size: 9.5))
                            .foregroundStyle(.white.opacity(0.6))
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.white.opacity(0.45))
                }
                .padding(8)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color.white.opacity(0.07))
                )
            }
            .buttonStyle(.plain)

            // 2. Photo Memory Frame ("可随时浏览照片，重温美好时刻")
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: moment.gradient,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                Image(systemName: moment.symbol)
                    .font(.system(size: 46))
                    .foregroundStyle(.white.opacity(0.22))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding(10)

                VStack(alignment: .leading, spacing: 3) {
                    HStack {
                        Text("📸 灵动相册 · \(moment.title)")
                            .font(.system(size: 10.5, weight: .bold))
                            .foregroundStyle(.white)
                        Spacer()
                        Button {
                            selectedPhotoThemeIndex = (selectedPhotoThemeIndex + 1) % photoMoments.count
                        } label: {
                            Image(systemName: "arrow.triangle.2.circlepath")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(.white.opacity(0.85))
                        }
                        .buttonStyle(.plain)
                        .help("切换相册回忆卡片")
                    }
                    Text(moment.subtitle)
                        .font(.system(size: 9.5))
                        .foregroundStyle(.white.opacity(0.85))
                        .lineLimit(1)
                }
                .padding(9)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func openFilePickerForShelf() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = true
        if panel.runModal() == .OK {
            store.addFilesToShelf(urls: panel.urls)
        }
    }

    private func handleDroppedProviders(_ providers: [NSItemProvider]) {
        for provider in providers {
            provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, _ in
                let resolvedURL: URL?
                if let data = item as? Data {
                    resolvedURL = URL(dataRepresentation: data, relativeTo: nil)
                } else if let url = item as? URL {
                    resolvedURL = url
                } else {
                    resolvedURL = nil
                }
                if let validURL = resolvedURL {
                    Task { @MainActor in
                        store.addFilesToShelf(urls: [validURL])
                    }
                }
            }
        }
    }

    private func createSampleImageInShelf() {
        let size = NSSize(width: 320, height: 200)
        let img = NSImage(size: size)
        img.lockFocus()
        NSColor.systemIndigo.setFill()
        NSBezierPath(rect: NSRect(origin: .zero, size: size)).fill()
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.boldSystemFont(ofSize: 22),
            .foregroundColor: NSColor.white
        ]
        ("AuraNotch Sample Card" as NSString).draw(at: NSPoint(x: 45, y: 90), withAttributes: attrs)
        img.unlockFocus()

        if let tiff = img.tiffRepresentation,
           let rep = NSBitmapImageRep(data: tiff),
           let png = rep.representation(using: .png, properties: [:]) {
            let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("AuraNotch_灵感卡片.png")
            try? png.write(to: tempURL)
            store.addFilesToShelf(urls: [tempURL])
        }
    }
}
