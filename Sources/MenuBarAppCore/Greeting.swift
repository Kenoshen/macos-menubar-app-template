/// Example of app logic kept free of AppKit so it can be unit tested.
/// Replace with the real app's logic.
public enum Greeting {
    public static func message(launchCount: Int) -> String {
        switch launchCount {
        case ...1: return "This is the first time you've said hello."
        default: return "You've said hello \(launchCount) times."
        }
    }
}
