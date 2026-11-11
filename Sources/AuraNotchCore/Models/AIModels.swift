import Foundation

public enum AIModelPreset: String, CaseIterable, Codable, Identifiable, Sendable {
    case deepSeekV3 = "deepseek-chat"
    case deepSeekR1 = "deepseek-reasoner"
    case qwenMax = "qwen-max"
    case glm45 = "glm-4.5"
    case doubaoSeed = "doubao-seed-1.6"
    case sparkDesk35 = "sparkdesk-v3.5"
    case ernie45 = "ernie-4.5"
    case customOpenAI = "custom-openai"

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .deepSeekV3: return "DeepSeek-V3"
        case .deepSeekR1: return "DeepSeek-R1 (深度推理)"
        case .qwenMax: return "Qwen-Max (通义千问)"
        case .glm45: return "GLM-4.5 (智谱清言)"
        case .doubaoSeed: return "Doubao-Seed (豆包)"
        case .sparkDesk35: return "SparkDesk-v3.5 (星火)"
        case .ernie45: return "Ernie-4.5 (文心一言)"
        case .customOpenAI: return "自定义 OpenAI 兼容服务"
        }
    }

    public var defaultBaseURL: String {
        switch self {
        case .deepSeekV3, .deepSeekR1: return "https://api.deepseek.com/v1"
        case .qwenMax: return "https://dashscope.aliyuncs.com/compatible-mode/v1"
        case .glm45: return "https://open.bigmodel.cn/api/paas/v4"
        case .doubaoSeed: return "https://ark.cn-beijing.volces.com/api/v3"
        case .sparkDesk35: return "https://spark-api-open.xf-yun.com/v1"
        case .ernie45: return "https://qianfan.baidubce.com/v2"
        case .customOpenAI: return "https://api.openai.com/v1"
        }
    }

    public var badgeColorHex: String {
        switch self {
        case .deepSeekV3: return "#3B82F6"
        case .deepSeekR1: return "#6366F1"
        case .qwenMax: return "#8B5CF6"
        case .glm45: return "#06B6D4"
        case .doubaoSeed: return "#10B981"
        case .sparkDesk35: return "#F59E0B"
        case .ernie45: return "#EC4899"
        case .customOpenAI: return "#14B8A6"
        }
    }
}

public enum AIChatRole: String, Codable, Sendable {
    case user = "user"
    case assistant = "assistant"
    case system = "system"
}

public struct AIChatMessage: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var role: AIChatRole
    public var content: String
    public var modelBadge: String
    public var attachedImagePaths: [String]
    public var agentActionProposal: AIAgentActionProposal?
    public var createdAt: Date

    public init(
        id: UUID = UUID(),
        role: AIChatRole,
        content: String,
        modelBadge: String,
        attachedImagePaths: [String] = [],
        agentActionProposal: AIAgentActionProposal? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.role = role
        self.content = content
        self.modelBadge = modelBadge
        self.attachedImagePaths = attachedImagePaths
        self.agentActionProposal = agentActionProposal
        self.createdAt = createdAt
    }
}

/// Represents an AI Agent action that can be visually approved by the user ("新增AI Agent 可视化、代理审批功能").
public struct AIAgentActionProposal: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var actionType: AgentActionType
    public var title: String
    public var payloadText: String
    public var isApproved: Bool?

    public enum AgentActionType: String, Codable, Sendable {
        case createTodos = "创建待办清单"
        case appendQuickNote = "写入临时速记"
        case startPomodoro = "启动专注番茄钟"
    }

    public init(
        id: UUID = UUID(),
        actionType: AgentActionType,
        title: String,
        payloadText: String,
        isApproved: Bool? = nil
    ) {
        self.id = id
        self.actionType = actionType
        self.title = title
        self.payloadText = payloadText
        self.isApproved = isApproved
    }
}
