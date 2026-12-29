import SwiftUI

/// 开屏动画开关（设置「外观 → 开屏动画」，默认开）
enum HGSplash {
    static let key = "hg.splash.on"
}

/// 开屏动画：猫系列统一一套（与 Meowdeo DDLaunchSplash / MeowlodySplashView
/// 同大小/位置/字号/时长/节奏，2026-12-29 核对三家代码对齐）——
/// 深蓝底 #1B2F5D + 图标 168 入场汇聚后只抖一下，
/// 「Meowdrama / 喵的短剧」随后浮现，整体上移淡出露出已在加载的首页。
/// 纯 overlay 盖在已启动的首页上，不挡数据加载；点按任意处立即跳过。
/// 单独回退：删本文件 + HGRootView 里 overlay 一段即可，其余功能不受影响。
struct HGSplashView: View {
    let dismiss: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false
    @State private var shakeX: CGFloat = 0
    @State private var exiting = false
    @State private var finished = false

    /// 猫系列深蓝，与 Meowdeo / Meowlody 开屏底一致。
    private let brandBlue = Color(red: 27 / 255, green: 47 / 255, blue: 93 / 255) // #1B2F5D
    private let lightBlue = Color(red: 169 / 255, green: 214 / 255, blue: 255 / 255) // #A9D6FF

    var body: some View {
        ZStack {
            brandBlue.ignoresSafeArea()

            // 图标与两行文字共用同一条竖直中轴：整组按全屏（含安全区外）
            // 精确居中，不被刘海/底部横条的安全区差把中心顶偏。
            VStack(alignment: .center, spacing: 30) {
                logo
                VStack(alignment: .center, spacing: 12) {
                    Text("Meowdrama")
                        .font(.system(size: 36, weight: .heavy))
                        .tracking(2)
                        .offset(x: 1)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white)
                    Capsule()
                        .fill(LinearGradient(colors: [lightBlue, .white, lightBlue],
                                             startPoint: .leading, endPoint: .trailing))
                        .frame(width: appeared ? 72 : 8, height: 3)
                    Text("喵的短剧")
                        .font(.system(size: 17, weight: .medium))
                        .tracking(3)
                        .offset(x: 1.5)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white.opacity(0.82))
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 16)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            .ignoresSafeArea()
            .offset(x: shakeX, y: exiting ? -24 : 0)
            .scaleEffect(exiting ? 1.04 : 1)
            .opacity(exiting ? 0 : 1)
        }
        .contentShape(Rectangle())
        .onTapGesture { finish() }
        .statusBarHidden(true)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Meowdrama，喵的短剧")
        .accessibilityAddTraits(.isButton)
        .accessibilityHint("点按跳过开屏")
        .accessibilityIdentifier("hg.splash")
        .task { await play() }
    }

    /// 透明底图标（SplashLogo）：不露方形底边，与另外两家同为 168×168。
    private var logo: some View {
        Image("SplashLogo")
            .resizable()
            .scaledToFit()
            .frame(width: 168, height: 168)
            .scaleEffect(appeared ? 1 : 0.82)
            .opacity(appeared ? 1 : 0)
            .accessibilityHidden(true)
    }

    private func play() async {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.78)) {
            appeared = true
        }
        try? await Task.sleep(for: .milliseconds(reduceMotion ? 650 : 540))
        guard !finished else { return }
        if !reduceMotion {
            for x: CGFloat in [-7, 6, -4, 2, 0] {
                withAnimation(.linear(duration: 0.045)) { shakeX = x }
                try? await Task.sleep(for: .milliseconds(45))
                guard !finished else { return }
            }
        }
        try? await Task.sleep(for: .milliseconds(reduceMotion ? 250 : 620))
        finish()
    }

    private func finish() {
        guard !finished else { return }
        finished = true
        withAnimation(.easeIn(duration: 0.32)) { exiting = true }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(340))
            dismiss()
        }
    }
}
