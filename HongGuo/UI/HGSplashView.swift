import SwiftUI

/// 开屏动画开关（设置「外观 → 开屏动画」，默认开）
enum HGSplash {
    static let key = "hg.splash.on"
}

/// 开屏动画：猫系列统一一套（与猫抖 DDLaunchSplash 同风格/时长/节奏）——
/// 深蓝底 #1B2F5D + 透明底图标轻晃一次（与 Meowdeo DDLaunchSplash 图标 96、标题 34、间距、动画时长一模一样，无进度线），
/// 「Meowdrama / 喵的短剧」随后浮现，整体上移淡出露出已在加载的首页。
/// 纯 overlay 盖在已启动的首页上，不挡数据加载；点按任意处立即跳过。
/// 单独回退：删本文件 + HGRootView 里 overlay 一段即可，其余功能不受影响。
struct HGSplashView: View {
    let dismiss: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var angle: Double = 0
    @State private var scale: CGFloat = 0.92
    @State private var exiting = false
    @State private var finished = false

    /// 猫系列深蓝，与 Meowdeo 开屏底一致。
    private let brandBlue = Color(red: 27 / 255, green: 47 / 255, blue: 93 / 255) // #1B2F5D

    var body: some View {
        ZStack {
            brandBlue.ignoresSafeArea()

            // 图标与两行文字共用同一条竖直中轴：整组按全屏（含安全区外）
            // 精确居中，不被刘海/底部横条的安全区差把中心顶偏。
            VStack(alignment: .center, spacing: 18) {
                logo
                VStack(alignment: .center, spacing: 6) {
                    Text("Meowdrama")
                        .font(.system(size: 34, weight: .bold))
                        .tracking(2)
                        // tracking 会在末字后也留一份间距，补回一半，
                        // 否则字面中心比中轴偏左 1pt。
                        .offset(x: 1)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white)
                    Text("喵的短剧")
                        .font(.subheadline)
                        .tracking(3)
                        .offset(x: 1.5)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white.opacity(0.85))
                }
                .frame(maxWidth: .infinity, alignment: .center)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            .ignoresSafeArea()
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

    /// 透明底图标（SplashLogo）：不露方形底边，与 Meowdeo 同为 96×96。
    private var logo: some View {
        Image("SplashLogo")
            .resizable()
            .scaledToFit()
            .frame(width: 96, height: 96)
            .rotationEffect(.degrees(angle))
            .scaleEffect(scale)
            .accessibilityHidden(true)
    }

    private func play() async {
        if !reduceMotion {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.45)) {
                angle = 6
                scale = 1
            }
            try? await Task.sleep(for: .milliseconds(280))
            guard !finished else { return }
            withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) { angle = 0 }
            try? await Task.sleep(for: .milliseconds(520))
        } else {
            scale = 1
            try? await Task.sleep(for: .milliseconds(700))
        }
        guard !finished else { return }
        finish()
    }

    private func finish() {
        guard !finished else { return }
        finished = true
        withAnimation(.easeOut(duration: 0.25)) { exiting = true }
        Task {
            try? await Task.sleep(for: .milliseconds(260))
            dismiss()
        }
    }
}
