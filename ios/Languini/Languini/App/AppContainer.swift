import Foundation

/// Simple DI container. Swap `grader` to `LLMAnswerGrader()` when Edge Function is wired.
@MainActor
final class AppContainer {
    let supabase: SupabaseClientProvider
    let contentRepository: ContentRepository
    let grader: any AnswerGrader
    let srsScheduler: SRSScheduler
    let speech: SpeechInputController
    let deviceID: String

    init(
        supabase: SupabaseClientProvider = SupabaseClientProvider(),
        grader: (any AnswerGrader)? = nil,
        srsScheduler: SRSScheduler = SRSScheduler(),
        speech: SpeechInputController = SpeechInputController()
    ) {
        self.supabase = supabase
        self.deviceID = DeviceIdentity.shared.id
        self.contentRepository = ContentRepository(supabase: supabase, deviceID: DeviceIdentity.shared.id)
        self.grader = grader ?? RuleBasedGrader()
        self.srsScheduler = srsScheduler
        self.speech = speech
    }
}
