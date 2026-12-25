#if canImport(SwiftUI)
    public import SwiftUI

    @available(
        iOS,
        deprecated: 17,
        message: "'WithPerceptionTracking' is no longer needed in iOS 17+."
    )
    @available(
        macOS,
        deprecated: 14,
        message: "'WithPerceptionTracking' is no longer needed in macOS 14+."
    )
    @available(
        watchOS,
        deprecated: 10,
        message: "'WithPerceptionTracking' is no longer needed in watchOS 10+."
    )
    @available(
        tvOS,
        deprecated: 17,
        message: "'WithPerceptionTracking' is no longer needed in tvOS 17+."
    )
    public struct WithPerceptionTracking<Content> {
        #if DEBUG
            private let content: () -> Content

            public var body: Content {
                _PerceptionLocals.$isInPerceptionTracking.withValue(true, operation: content)
            }

            @_disfavoredOverload
            public init(content: @escaping @autoclosure () -> Content) {
                self.content = content
            }
        #else
            private let content: Content

            public var body: Content {
                content
            }

            @_disfavoredOverload
            public init(content: @escaping @autoclosure () -> Content) {
                self.content = content()
            }
        #endif
    }

    @available(iOS 15, macOS 12, tvOS 15, watchOS 8, *)
    extension WithPerceptionTracking: AccessibilityRotorContent
    where Content: AccessibilityRotorContent {
        public init(@AccessibilityRotorContentBuilder content: @escaping () -> Content) {
            self.init(content: content())
        }
    }

    @available(iOS 14, macOS 11, *)
    @available(tvOS, unavailable)
    @available(watchOS, unavailable)
    extension WithPerceptionTracking: Commands where Content: Commands {
        public init(@CommandsBuilder content: @escaping () -> Content) {
            self.init(content: content())
        }
    }

    @available(iOS 14, macOS 11, tvOS 14, watchOS 7, *)
    extension WithPerceptionTracking: CustomizableToolbarContent
    where Content: CustomizableToolbarContent {
    }

    @available(iOS 14, macOS 11, tvOS 14, watchOS 7, *)
    extension WithPerceptionTracking: Scene where Content: Scene {
        public init(@SceneBuilder content: @escaping () -> Content) {
            self.init(content: content())
        }
    }

    @available(iOS 16, macOS 12, *)
    @available(tvOS, unavailable)
    @available(watchOS, unavailable)
    extension WithPerceptionTracking: TableColumnContent where Content: TableColumnContent {
        public typealias TableRowValue = Content.TableRowValue
        public typealias TableColumnSortComparator = Content.TableColumnSortComparator
        public typealias TableColumnBody = Never

        public init<R, C>(@TableColumnBuilder<R, C> content: @escaping () -> Content)
        where R == Content.TableRowValue, C == Content.TableColumnSortComparator {
            self.init(content: content())
        }

        nonisolated public var tableColumnBody: Never {
            fatalError("SwiftUI never asks for a body of type Never.")
        }

        nonisolated public static func _makeContent(
            content: _GraphValue<WithPerceptionTracking<Content>>,
            inputs: _TableColumnInputs
        ) -> _TableColumnOutputs {
            Content._makeContent(content: content[\.body], inputs: inputs)
        }
    }

    @available(iOS 16, macOS 12, *)
    @available(tvOS, unavailable)
    @available(watchOS, unavailable)
    extension WithPerceptionTracking: TableRowContent where Content: TableRowContent {
        public typealias TableRowValue = Content.TableRowValue
        public typealias TableRowBody = Never

        public init<R>(@TableRowBuilder<R> content: @escaping () -> Content)
        where R == Content.TableRowValue {
            self.init(content: content())
        }

        nonisolated public var tableRowBody: Never {
            fatalError("SwiftUI never asks for a body of type Never.")
        }
    }

    @available(iOS 14, macOS 11, tvOS 14, watchOS 7, *)
    extension WithPerceptionTracking: ToolbarContent where Content: ToolbarContent {
        public init(@ToolbarContentBuilder content: @escaping () -> Content) {
            self.init(content: content())
        }
    }

    extension WithPerceptionTracking: View where Content: View {
        public init(@ViewBuilder content: @escaping () -> Content) {
            self.init(content: content())
        }
    }

    #if canImport(Charts)
        public import Charts

        @available(iOS 16, macOS 13, tvOS 16, watchOS 9, *)
        extension WithPerceptionTracking: ChartContent where Content: ChartContent {
            @_disfavoredOverload
            public init(@ChartContentBuilder content: @escaping () -> Content) {
                self.init(content: content())
            }
        }
    #endif
#endif
