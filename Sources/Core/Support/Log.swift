import os

enum Log {
    private static let subsystem = "studio.claywheel.cplay"

    static let storage = Logger(subsystem: subsystem, category: "storage")
    static let sound = Logger(subsystem: subsystem, category: "sound")
    static let board = Logger(subsystem: subsystem, category: "board")
}
