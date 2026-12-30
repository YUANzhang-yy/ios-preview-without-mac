import SwiftUI

// MARK: - 剪纸风颜色
extension Color {
    static let deepGreen   = Color(hex: 0x2B5527)
    static let paperGreen  = Color(hex: 0x6FA84A)
    static let paperLime   = Color(hex: 0x9BCB3C)
    static let paperCream  = Color(hex: 0xEAE0B8)
    static let paperYellow = Color(hex: 0xF2D04B)
    static let paperRed    = Color(hex: 0xE0533A)
    static let paperOrange = Color(hex: 0xD47A2C)
    static let paperKhaki  = Color(hex: 0xB5A67E)
    static let ink         = Color(hex: 0x141414)
    static let paperWhite  = Color(hex: 0xF7F3E3)

    init(hex: UInt) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xff) / 255,
                  green: Double((hex >> 8) & 0xff) / 255,
                  blue: Double(hex & 0xff) / 255,
                  opacity: 1)
    }
}

// MARK: - 数据
struct PaperPlot: Identifiable {
    let id = UUID()
    let code: String
    let name: String
    let price: String
    let statusEmoji: String
    let statusText: String
    let rotation: Double
    let offset: CGSize
    let paperColor: Color
    let figure: PaperFigure
    let mapHint: String
}

enum PaperFigure {
    case basket, scallion, pepper, watermelon, blindBox
}

// MARK: - 主界面
struct ContentView: View {
    @State private var flipped: Set<UUID> = []
    @State private var showBlindBox = false
    @State private var selectedTool = 0

    let plots: [PaperPlot] = [
        PaperPlot(code: "A08", name: "向阳全托地", price: "¥1580", statusEmoji: "🙂", statusText: "可认养 · 全托管家",
                  rotation: -4, offset: CGSize(width: -8, height: 0),
                  paperColor: .paperCream, figure: .basket, mapHint: "☀️ 向阳 50m"),
        PaperPlot(code: "B12", name: "临溪亲子地", price: "¥300", statusEmoji: "😆", statusText: "热门 · 自主管理",
                  rotation: 3, offset: CGSize(width: 12, height: 0),
                  paperColor: .paperGreen, figure: .scallion, mapHint: "💧 临溪 20m"),
        PaperPlot(code: "C03", name: "青椒隐藏地", price: "¥520", statusEmoji: "😠", statusText: "抢手中 · 仅剩1块",
                  rotation: -2, offset: CGSize(width: -4, height: 0),
                  paperColor: .paperLime, figure: .pepper, mapHint: "🌶️ 近农具房"),
        PaperPlot(code: "D?", name: "盲盒福地", price: "???", statusEmoji: "😶", statusText: "撕开胶带揭晓",
                  rotation: 5, offset: CGSize(width: 10, height: 0),
                  paperColor: .paperYellow, figure: .blindBox, mapHint: "🎁 随机惊喜")
    ]

    var body: some View {
        ZStack {
            Color.deepGreen.ignoresSafeArea()

            // 背景剪纸碎纸屑
            PaperConfetti()

            VStack(spacing: 0) {
                // 顶部剪纸标题
                header
                    .padding(.horizontal, 20)
                    .padding(.top, 12)

                // 散落剪纸地块
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        ForEach(plots) { plot in
                            plotPaperCard(plot)
                                .padding(.horizontal, 22)
                        }
                    }
                    .padding(.top, 20)
                    .padding(.bottom, 140)
                }
            }

            // 底部剪纸工具带
            VStack {
                Spacer()
                toolBelt
                    .padding(.horizontal, 16)
                    .padding(.bottom, 10)
            }
        }
        .sheet(isPresented: $showBlindBox) {
            BlindBoxSheet()
                .presentationDetents([.medium])
        }
    }

    // MARK: 顶部
    private var header: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 4) {
                Text("大福村 · 田趣园")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(.paperKhaki)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.paperKhaki.opacity(0.18))
                    .clipShape(RoughCapsule())
                Text("福田里")
                    .font(.system(size: 42, weight: .black, design: .rounded))
                    .foregroundColor(.paperCream)
                    .rotationEffect(.degrees(-2))
                    .shadow(color: .black.opacity(0.35), radius: 0, x: 3, y: 3)
            }
            Spacer()
            // 暴躁锄头
            HoeFaceView()
                .frame(width: 72, height: 72)
                .rotationEffect(.degrees(8))
                .offset(y: 6)
        }
    }

    // MARK: 剪纸地块卡片
    private func plotPaperCard(_ plot: PaperPlot) -> some View {
        let isFlipped = flipped.contains(plot.id)

        return ZStack {
            // 背后阴影纸片
            IrregularPaperShape()
                .fill(Color.black.opacity(0.28))
                .offset(x: 6, y: 7)

            // 正面内容
            Group {
                if isFlipped {
                    backMapView(plot)
                } else {
                    frontContentView(plot)
                }
            }
            .frame(height: 190)
            .background(
                IrregularPaperShape()
                    .fill(plot.paperColor)
            )
            .clipShape(IrregularPaperShape())
            .overlay(
                // 胶带十字补丁
                ZStack {
                    TapeCross()
                        .frame(width: 34, height: 34)
                        .opacity(0.85)
                        .offset(x: 110, y: -62)
                }
            )
        }
        .frame(height: 200)
        .rotationEffect(.degrees(plot.rotation))
        .offset(plot.offset)
        .rotation3DEffect(
            .degrees(isFlipped ? 180 : 0),
            axis: (x: 0, y: 1, z: 0)
        )
        .animation(.spring(response: 0.5, dampingFraction: 0.75), value: isFlipped)
        .onTapGesture {
            if plot.figure == .blindBox {
                showBlindBox = true
            } else {
                withAnimation { toggleFlip(plot.id) }
            }
        }
    }

    private func toggleFlip(_ id: UUID) {
        if flipped.contains(id) { flipped.remove(id) } else { flipped.insert(id) }
    }

    // MARK: 卡片正面
    private func frontContentView(_ plot: PaperPlot) -> some View {
        HStack(spacing: 12) {
            // 剪纸角色
            PaperFigureView(figure: plot.figure)
                .frame(width: 92, height: 118)

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Text(plot.code)
                        .font(.system(size: 16, weight: .black, design: .monospaced))
                        .foregroundColor(.ink)
                    Text(plot.statusEmoji)
                        .font(.system(size: 18))
                }
                Text(plot.name)
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundColor(.ink)
                Text(plot.statusText)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.ink.opacity(0.7))

                Spacer()

                HStack(alignment: .bottom) {
                    Text(plot.price)
                        .font(.system(size: 20, weight: .black, design: .rounded))
                        .foregroundColor(.paperRed)
                    Spacer()
                    Text("点我翻面 🗺️")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.paperWhite)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.ink)
                        .clipShape(RoughCapsule())
                }
            }
            .padding(.vertical, 18)
            .padding(.trailing, 14)
        }
        .padding(.leading, 10)
    }

    // MARK: 卡片背面地图
    private func backMapView(_ plot: PaperPlot) -> some View {
        ZStack {
            Color.paperCream.opacity(0.92)
            GeometryReader { geo in
                let w = geo.size.width, h = geo.size.height
                // 溪流
                Path { p in
                    p.move(to: CGPoint(x: 0, y: h * 0.68))
                    p.addCurve(to: CGPoint(x: w, y: h * 0.72),
                               control1: CGPoint(x: w * 0.3, y: h * 0.5),
                               control2: CGPoint(x: w * 0.65, y: h * 0.9))
                }
                .stroke(Color(hex: 0x7FB7C9), style: StrokeStyle(lineWidth: 10, lineCap: .round))
                // 小路
                Path { p in
                    p.move(to: CGPoint(x: 16, y: h * 0.3))
                    p.addQuadCurve(to: CGPoint(x: w - 16, y: h * 0.28),
                                   control: CGPoint(x: w * 0.5, y: h * 0.42))
                }
                .stroke(Color.ink.opacity(0.5), style: StrokeStyle(lineWidth: 3, dash: [8, 8]))
                // 高亮地块
                PolygonShape(sides: 5)
                    .fill(Color.paperLime)
                    .frame(width: 64, height: 52)
                    .overlay(
                        Text(plot.code)
                            .font(.system(size: 14, weight: .black, design: .monospaced))
                            .foregroundColor(.ink)
                    )
                    .rotationEffect(.degrees(-6))
                    .position(x: w * 0.46, y: h * 0.45)
                // 提示气泡
                Text(plot.mapHint)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.paperCream)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.ink)
                    .clipShape(RoughCapsule())
                    .position(x: w * 0.34, y: h * 0.18)
            }
            VStack {
                Spacer()
                Text("再点翻回实景 ↩️")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.ink.opacity(0.6))
                    .padding(.bottom, 10)
            }
        }
        .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
    }

    // MARK: 底部工具带
    private var toolBelt: some View {
        HStack(spacing: 0) {
            toolItem(emoji: "🧺", title: "地块", index: 0)
            toolItem(emoji: "🗺️", title: "田趣图", index: 1)
            toolItem(emoji: "🪴", title: "我的田", index: 2)
            toolItem(emoji: "📒", title: "手账", index: 3)
            toolItem(emoji: "👤", title: "我", index: 4)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 6)
        .background(
            IrregularPaperShape()
                .fill(Color.paperCream)
                .shadow(color: .black.opacity(0.3), radius: 0, x: 3, y: 4)
        )
        .overlay(
            TapeCross().frame(width: 26, height: 26).offset(x: -140, y: -34)
        )
    }

    private func toolItem(emoji: String, title: String, index: Int) -> some View {
        Button {
            selectedTool = index
        } label: {
            VStack(spacing: 2) {
                Text(emoji).font(.system(size: 20))
                Text(title)
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundColor(.ink)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .background(
                selectedTool == index
                ? PolygonShape(sides: 6).fill(Color.paperLime).opacity(0.85)
                : nil
            )
        }
    }
}

// MARK: - 剪纸角色绘制
struct PaperFigureView: View {
    let figure: PaperFigure

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                switch figure {
                case .basket:
                    // 卡其篮子 + 十字补丁 + 皱眉大眼
                    PolygonShape(sides: 4)
                        .fill(Color.paperKhaki)
                        .frame(width: w * 0.8, height: h * 0.45)
                        .rotationEffect(.degrees(-4))
                        .position(x: w * 0.5, y: h * 0.55)
                    // 提手
                    Path { p in
                        p.move(to: CGPoint(x: w * 0.2, y: h * 0.4))
                        p.addLine(to: CGPoint(x: w * 0.34, y: h * 0.16))
                        p.addLine(to: CGPoint(x: w * 0.7, y: h * 0.2))
                        p.addLine(to: CGPoint(x: w * 0.82, y: h * 0.4))
                    }
                    .stroke(Color.paperKhaki, lineWidth: 6)
                    // 眼睛
                    GoofyEyes(eyeSize: 16, angry: true)
                        .position(x: w * 0.5, y: h * 0.42)
                    // 补丁
                    TapeCross().frame(width: 18, height: 18)
                        .position(x: w * 0.72, y: h * 0.62)

                case .scallion:
                    // 两根歪斜长条菜
                    ForEach(0..<2, id: \.self) { i in
                        let x = i == 0 ? w * 0.32 : w * 0.64
                        let rot = i == 0 ? -6.0 : 5.0
                        ZStack {
                            PolygonShape(sides: 4)
                                .fill(Color.paperCream)
                                .frame(width: w * 0.22, height: h * 0.42)
                                .offset(y: -h * 0.16)
                            PolygonShape(sides: 4)
                                .fill(Color.paperGreen)
                                .frame(width: w * 0.22, height: h * 0.44)
                                .offset(y: h * 0.18)
                            GoofyEyes(eyeSize: 13, angry: false)
                                .offset(y: -h * 0.02)
                        }
                        .rotationEffect(.degrees(rot))
                        .position(x: x, y: h * 0.52)
                    }

                case .pepper:
                    // 草绿多边形环 + 大嘴 + 尖牙
                    PolygonShape(sides: 7)
                        .fill(Color.paperGreen)
                        .frame(width: w * 0.82, height: h * 0.72)
                        .position(x: w * 0.5, y: h * 0.52)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.deepGreen)
                        .frame(width: w * 0.46, height: h * 0.28)
                        .position(x: w * 0.5, y: h * 0.58)
                    GoofyEyes(eyeSize: 16, angry: false)
                        .position(x: w * 0.5, y: h * 0.4)

                case .watermelon:
                    // 四块红多边形 + 黄边
                    VStack(spacing: 4) {
                        HStack(spacing: 4) {
                            PolygonShape(sides: 4).fill(Color.paperRed).frame(width: 28, height: 28)
                            PolygonShape(sides: 4).fill(Color.paperRed).frame(width: 28, height: 28)
                        }
                        HStack(spacing: 4) {
                            PolygonShape(sides: 4).fill(Color.paperRed).frame(width: 28, height: 28)
                            PolygonShape(sides: 4).fill(Color.paperRed).frame(width: 28, height: 28)
                        }
                    }
                    .padding(6)
                    .background(PolygonShape(sides: 6).fill(Color.paperYellow))
                    .rotationEffect(.degrees(3))
                    .position(x: w * 0.5, y: h * 0.52)

                case .blindBox:
                    // 封条盲盒
                    PolygonShape(sides: 5)
                        .fill(Color.paperYellow)
                        .frame(width: w * 0.76, height: h * 0.72)
                    Text("？")
                        .font(.system(size: 42, weight: .black, design: .rounded))
                        .foregroundColor(.ink.opacity(0.75))
                    TapeCross()
                        .frame(width: 34, height: 34)
                        .rotationEffect(.degrees(18))
                }
            }
        }
    }
}

// MARK: - 白眼粗眉组件
struct GoofyEyes: View {
    let eyeSize: CGFloat
    let angry: Bool

    var body: some View {
        VStack(spacing: 2) {
            HStack(spacing: eyeSize * 0.35) {
                eye
                eye
            }
            // 眉毛
            HStack(spacing: eyeSize * 0.1) {
                Capsule().fill(Color.ink).frame(width: eyeSize * 0.9, height: 3)
                    .rotationEffect(.degrees(angry ? 16 : -6))
                Capsule().fill(Color.ink).frame(width: eyeSize * 0.9, height: 3)
                    .rotationEffect(.degrees(angry ? -16 : 6))
            }
            // 嘴
            Path { p in
                p.move(to: CGPoint(x: 0, y: 0))
                p.addQuadCurve(to: CGPoint(x: eyeSize * 1.2, y: 0),
                               control: CGPoint(x: eyeSize * 0.6, y: angry ? -6 : 8))
            }
            .stroke(Color.ink, style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
            .frame(width: eyeSize * 1.2, height: 10)
        }
    }

    private var eye: some View {
        ZStack {
            Circle().fill(Color.paperWhite).frame(width: eyeSize, height: eyeSize)
            Circle().fill(Color.ink).frame(width: eyeSize * 0.52, height: eyeSize * 0.52)
                .offset(x: 1.5, y: 1)
        }
    }
}

// MARK: - 暴躁锄头
struct HoeFaceView: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                // 手柄
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.paperOrange)
                    .frame(width: w * 0.7, height: h * 0.16)
                    .rotationEffect(.degrees(-18))
                    .position(x: w * 0.35, y: h * 0.34)
                // 锄头块
                PolygonShape(sides: 4)
                    .fill(Color.paperKhaki)
                    .frame(width: w * 0.44, height: h * 0.44)
                    .rotationEffect(.degrees(8))
                    .position(x: w * 0.72, y: h * 0.42)
                GoofyEyes(eyeSize: 12, angry: true)
                    .position(x: w * 0.72, y: h * 0.42)
            }
        }
    }
}

// MARK: - 剪纸形状 & 装饰
struct IrregularPaperShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width, h = rect.height
        // 不规则折角矩形
        p.move(to: CGPoint(x: w * 0.02, y: h * 0.06))
        p.addLine(to: CGPoint(x: w * 0.42, y: 0))
        p.addLine(to: CGPoint(x: w * 0.96, y: h * 0.03))
        p.addLine(to: CGPoint(x: w, y: h * 0.48))
        p.addLine(to: CGPoint(x: w * 0.97, y: h * 0.94))
        p.addLine(to: CGPoint(x: w * 0.56, y: h))
        p.addLine(to: CGPoint(x: w * 0.04, y: h * 0.97))
        p.addLine(to: CGPoint(x: 0, y: h * 0.52))
        p.closeSubpath()
        return p
    }
}

struct PolygonShape: Shape {
    let sides: Int
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        var p = Path()
        for i in 0..<sides {
            let angle = (Double(i) / Double(sides)) * 2 * .pi - .pi / 2
            let pt = CGPoint(x: center.x + CGFloat(cos(angle)) * radius * 1.05,
                             y: center.y + CGFloat(sin(angle)) * radius * 0.95)
            if i == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
        }
        p.closeSubpath()
        return p
    }
}

struct RoughCapsule: Shape {
    func path(in rect: CGRect) -> Path {
        RoundedRectangle(cornerRadius: rect.height / 2)
            .path(in: rect)
            .applying(CGAffineTransform(rotationAngle: -0.03))
    }
}

struct TapeCross: View {
    var body: some View {
        ZStack {
            Rectangle().fill(Color.paperWhite).frame(width: 26, height: 6)
            Rectangle().fill(Color.paperWhite).frame(width: 6, height: 26)
        }
        .opacity(0.9)
        .rotationEffect(.degrees(12))
    }
}

struct PaperConfetti: View {
    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<10, id: \.self) { i in
                    PolygonShape(sides: 3 + i % 3)
                        .fill([Color.paperKhaki, .paperLime, .paperOrange][i % 3].opacity(0.12))
                        .frame(width: 18 + CGFloat(i % 4) * 8)
                        .rotationEffect(.degrees(Double(i) * 37))
                        .position(x: geo.size.width * CGFloat((i * 37 % 100)) / 100,
                                  y: geo.size.height * CGFloat((i * 53 % 100)) / 100)
                }
            }
        }
        .ignoresSafeArea()
    }
}

struct BlindBoxSheet: View {
    var body: some View {
        ZStack {
            Color.deepGreen.ignoresSafeArea()
            VStack(spacing: 16) {
                Text("✂️ 撕开胶带")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundColor(.paperCream)
                Text("随机福地：可能临溪、向阳或带小果园")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.paperKhaki)
                PolygonShape(sides: 6)
                    .fill(Color.paperYellow)
                    .frame(width: 140, height: 140)
                    .overlay(
                        Text("🎁")
                            .font(.system(size: 50))
                    )
                Button {
                    // dismiss
                } label: {
                    Text("抽一块试试")
                        .font(.system(size: 16, weight: .black))
                        .foregroundColor(.ink)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 12)
                        .background(Color.paperLime)
                        .clipShape(RoughCapsule())
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
