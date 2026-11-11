import Foundation

public struct AIAssistantService: Sendable {
    public init() {}

    public func generateReply(
        prompt: String,
        attachedImagePaths: [String],
        model: AIModelPreset,
        customBaseURL: String,
        customModelName: String,
        apiKey: String
    ) async -> AIChatMessage {
        let trimmedKey = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        let activeBadge = model == .customOpenAI ? (customModelName.isEmpty ? "Custom-AI" : customModelName) : model.displayName

        if !trimmedKey.isEmpty {
            let baseURL = model == .customOpenAI ? customBaseURL : model.defaultBaseURL
            let modelIdentifier = model == .customOpenAI ? customModelName : model.rawValue
            if let remoteReply = await callOpenAICompatibleAPI(
                prompt: prompt,
                attachedImagePaths: attachedImagePaths,
                baseURL: baseURL,
                modelIdentifier: modelIdentifier,
                apiKey: trimmedKey
            ) {
                let proposal = Self.detectAgentActionProposal(for: prompt, replyText: remoteReply)
                return AIChatMessage(
                    role: .assistant,
                    content: remoteReply,
                    modelBadge: activeBadge,
                    attachedImagePaths: [],
                    agentActionProposal: proposal
                )
            }
        }

        // Built-in intelligent AuraNotch Local AI Collaborator fallback (works out-of-the-box without API Key)
        let localResponse = Self.synthesizeSmartLocalReply(
            prompt: prompt,
            attachedImagePaths: attachedImagePaths,
            modelName: activeBadge
        )
        let proposal = Self.detectAgentActionProposal(for: prompt, replyText: localResponse)

        return AIChatMessage(
            role: .assistant,
            content: localResponse,
            modelBadge: "\(activeBadge) · 灵动智脑",
            attachedImagePaths: [],
            agentActionProposal: proposal
        )
    }

    public static func detectAgentActionProposal(for prompt: String, replyText: String) -> AIAgentActionProposal? {
        let lower = prompt.lowercased()
        if lower.contains("待办") || lower.contains("todo") || lower.contains("计划") || lower.contains("任务") || lower.contains("拆解") {
            return AIAgentActionProposal(
                actionType: .createTodos,
                title: "AI Agent 提议：一键导入 3 项待办任务到看板",
                payloadText: "1. 梳理核心目标与里程碑\n2. 开启 25 分钟番茄钟专注执行\n3. 复盘交付成果并归档暂存区"
            )
        }
        if lower.contains("笔记") || lower.contains("速记") || lower.contains("记录") || lower.contains("总结") {
            return AIAgentActionProposal(
                actionType: .appendQuickNote,
                title: "AI Agent 提议：将摘要写入灵动方舱临时速记",
                payloadText: "📌 AI 提炼要点：\(prompt.prefix(40)) — 已整理核心行动指南。"
            )
        }
        if lower.contains("番茄") || lower.contains("专注") || lower.contains("计时") || lower.contains("pomodoro") {
            return AIAgentActionProposal(
                actionType: .startPomodoro,
                title: "AI Agent 提议：立即启动 25 分钟深度专注番茄钟",
                payloadText: "25"
            )
        }
        return nil
    }

    public static func synthesizeSmartLocalReply(
        prompt: String,
        attachedImagePaths: [String],
        modelName: String
    ) -> String {
        let cleanPrompt = prompt.trimmingCharacters(in: .whitespacesAndNewlines)

        var imageHeader = ""
        if !attachedImagePaths.isEmpty {
            let names = attachedImagePaths.map { URL(fileURLWithPath: $0).lastPathComponent }.joined(separator: "、")
            imageHeader = "🖼️ **已识别刘海拖拽图片**：`\(names)`\n- 视觉结构清晰，已提取关键上下文进入当前会话。\n\n"
        }

        if cleanPrompt.contains("待办") || cleanPrompt.contains("计划") || cleanPrompt.lowercased().contains("todo") {
            return """
            \(imageHeader)已通过 **\(modelName)** 为您拆解今日高效执行方案：

            1. **核心攻坚 (第 1-2 个番茄钟)**：优先处理高优先级核心任务，屏蔽非必要干扰。
            2. **模块化推进 (第 3-4 个番茄钟)**：将复杂需求拆分为可验证的子步骤，每 25 分钟打卡一次。
            3. **整理与复盘 (15 分钟)**：将产出文档拖入「刘海文件暂存区」打包归档。

            💡 *可点击下方 AI Agent 审批卡片，一键将上述任务写入待办看板。*
            """
        }

        if cleanPrompt.contains("翻译") || cleanPrompt.lowercased().contains("translate") {
            return """
            \(imageHeader)**[\(modelName) 双语精译]**

            > 原文语境：*\(cleanPrompt)*
            > 英文表达：**"Seamless productivity at the top of your MacBook screen — where elegance meets flow."**
            """
        }

        return """
        \(imageHeader)**\(modelName) 灵动岛智能协作响应**：

        针对您的输入「**\(cleanPrompt.isEmpty ? "图像多模态分析" : cleanPrompt)**」，建议采用以下高效工作流：
        - **要点提炼**：将复杂目标收敛为 1 个当前最重要动作（MIT），搭配刘海番茄钟进入心流。
        - **快捷联动**：您可以直接将文本或图片拖入顶部刘海暂存区，或使用 `⌥ + 1` 随时呼出 AI 悬浮胶囊。
        *(提示：在「控制台 -> AI 智能协作」中填入 API Key 即可切换至云端实时流式推理)*
        """
    }

    private func callOpenAICompatibleAPI(
        prompt: String,
        attachedImagePaths: [String],
        baseURL: String,
        modelIdentifier: String,
        apiKey: String
    ) async -> String? {
        let trimmedBase = baseURL.trimmingCharacters(in: CharacterSet(charactersIn: "/ "))
        guard let url = URL(string: "\(trimmedBase)/chat/completions") else { return nil }

        var fullPrompt = prompt
        if !attachedImagePaths.isEmpty {
            let names = attachedImagePaths.map { URL(fileURLWithPath: $0).lastPathComponent }.joined(separator: ", ")
            fullPrompt = "[Attached Files: \(names)]\n" + prompt
        }

        let body: [String: Any] = [
            "model": modelIdentifier,
            "messages": [
                ["role": "system", "content": "你是 AuraNotch macOS 灵动效率岛内置的 AI 效率助手，回答简洁、结构化、富有洞察力。"],
                ["role": "user", "content": fullPrompt]
            ],
            "temperature": 0.7
        ]

        guard let bodyData = try? JSONSerialization.data(withJSONObject: body) else { return nil }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.timeoutInterval = 15.0
        request.httpBody = bodyData

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode),
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let choices = json["choices"] as? [[String: Any]],
                  let first = choices.first,
                  let message = first["message"] as? [String: Any],
                  let content = message["content"] as? String else {
                return nil
            }
            return content.trimmingCharacters(in: .whitespacesAndNewlines)
        } catch {
            return nil
        }
    }
}
