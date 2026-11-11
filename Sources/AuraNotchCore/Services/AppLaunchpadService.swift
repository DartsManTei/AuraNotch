import Foundation
import AppKit

public struct LaunchpadEntry: Identifiable, Codable, Equatable, Sendable {
    public var id: String { path }
    public var name: String
    public var path: String
    public var isDirectoryFolder: Bool
    public var parentFolderPath: String
    public var sourceCategory: SourceCategory
    public var isPinnedFavorite: Bool

    public enum SourceCategory: String, CaseIterable, Codable, Sendable {
        case all = "全部应用"
        case userApps = "常用软件"
        case systemApps = "系统内置"
        case utilities = "实用工具"
    }

    public init(
        name: String,
        path: String,
        isDirectoryFolder: Bool = false,
        parentFolderPath: String = "/Applications",
        sourceCategory: SourceCategory = .userApps,
        isPinnedFavorite: Bool = false
    ) {
        self.name = name
        self.path = path
        self.isDirectoryFolder = isDirectoryFolder
        self.parentFolderPath = parentFolderPath
        self.sourceCategory = sourceCategory
        self.isPinnedFavorite = isPinnedFavorite
    }
}

public enum LaunchpadSortOrder: String, CaseIterable, Codable, Identifiable, Sendable {
    case nameAsc = "名称 A→Z"
    case nameDesc = "名称 Z→A"
    case favoritesFirst = "常用收藏优先"

    public var id: String { rawValue }
}

public struct AppLaunchpadService {
    public init() {}

    public static func scanApplications(pinnedPaths: Set<String> = []) -> [LaunchpadEntry] {
        let fm = FileManager.default
        var results: [LaunchpadEntry] = []
        var seenPaths = Set<String>()

        let roots: [(String, LaunchpadEntry.SourceCategory)] = [
            ("/Applications", .userApps),
            ("/System/Applications", .systemApps),
            ("/System/Applications/Utilities", .utilities),
            ((NSHomeDirectory() as NSString).appendingPathComponent("Applications"), .userApps)
        ]

        for (rootPath, category) in roots {
            guard let items = try? fm.contentsOfDirectory(atPath: rootPath) else { continue }
            for item in items {
                guard !item.hasPrefix(".") else { continue }
                let fullPath = (rootPath as NSString).appendingPathComponent(item)
                guard !seenPaths.contains(fullPath) else { continue }

                var isDir: ObjCBool = false
                guard fm.fileExists(atPath: fullPath, isDirectory: &isDir) else { continue }

                if item.hasSuffix(".app") {
                    seenPaths.insert(fullPath)
                    let localizedName = cleanAppDisplayName(atPath: fullPath, fallback: item)
                    results.append(
                        LaunchpadEntry(
                            name: localizedName,
                            path: fullPath,
                            isDirectoryFolder: false,
                            parentFolderPath: rootPath,
                            sourceCategory: category,
                            isPinnedFavorite: pinnedPaths.contains(fullPath)
                        )
                    )
                } else if isDir.boolValue && rootPath == "/Applications" {
                    // Check if subfolder contains any .app bundles ("支持子文件夹识别")
                    if let subItems = try? fm.contentsOfDirectory(atPath: fullPath),
                       subItems.contains(where: { $0.hasSuffix(".app") }) {
                        seenPaths.insert(fullPath)
                        let folderName = fm.displayName(atPath: fullPath)
                        results.append(
                            LaunchpadEntry(
                                name: folderName,
                                path: fullPath,
                                isDirectoryFolder: true,
                                parentFolderPath: rootPath,
                                sourceCategory: category,
                                isPinnedFavorite: false
                            )
                        )
                        for sub in subItems where sub.hasSuffix(".app") {
                            let subPath = (fullPath as NSString).appendingPathComponent(sub)
                            guard !seenPaths.contains(subPath) else { continue }
                            seenPaths.insert(subPath)
                            let localizedSubName = cleanAppDisplayName(atPath: subPath, fallback: sub)
                            results.append(
                                LaunchpadEntry(
                                    name: localizedSubName,
                                    path: subPath,
                                    isDirectoryFolder: false,
                                    parentFolderPath: fullPath,
                                    sourceCategory: category,
                                    isPinnedFavorite: pinnedPaths.contains(subPath)
                                )
                            )
                        }
                    }
                }
            }
        }

        return results.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    public static func cleanAppDisplayName(atPath path: String, fallback: String) -> String {
        let display = FileManager.default.displayName(atPath: path)
        if display.hasSuffix(".app") {
            return String(display.dropLast(4))
        }
        if !display.isEmpty {
            return display
        }
        return fallback.replacingOccurrences(of: ".app", with: "")
    }
}
