import SwiftUI

/// A static sunset behind a working preview of the island's two states.
private struct Coast: View {
    var body: some View {
        Canvas { ctx, size in
            func rgb(_ n: Int) -> Color {
                Color(red: Double(n >> 16)/255, green: Double((n >> 8) & 255)/255, blue: Double(n & 255)/255)
            }
            func gradient(_ rect: CGRect, _ colors: [Int]) {
                ctx.fill(Path(rect), with: .linearGradient(Gradient(colors: colors.map(rgb)),
                    startPoint: rect.origin, endPoint: CGPoint(x: 0, y: rect.maxY)))
            }
            let w = size.width
            let center = CGPoint(x: w/2, y: 239)
            gradient(CGRect(origin: .zero, size: size), [0x100f23,0x462344,0xe44263,0xff9364,0x230e25,0x0d0c13])
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .radialGradient(
                Gradient(colors: [rgb(0xff9951), rgb(0xff364c).opacity(0)]), center: center, startRadius: 12, endRadius: 191))
            for i in 1...104 {
                let r = i % 9 == 0 ? 1.6 : 0.85
                ctx.fill(Path(ellipseIn: CGRect(x: Double(i*113%303), y: Double(i*i*47%181), width:r,height:r)),
                         with: .color(.white.opacity(Double(i%7+1)/11)))
            }
            ctx.fill(Path(ellipseIn: CGRect(x:w/2-48,y:191,width:96,height:96)),
                     with:.linearGradient(Gradient(colors:[rgb(0xfff6cf),rgb(0xffac68)]),
                                          startPoint:CGPoint(x:0,y:191),endPoint:CGPoint(x:0,y:281)))
            gradient(CGRect(x:0,y:277,width:w,height:size.height-277), [0xff765a,0x8a2247,0x25142c,0x100d18,0x100d18])
            for i in 0..<180 {
                let y = Double(i*37%98)
                let x = Double((i*151)%319)
                let light = abs(x-w/2) < 12+y*0.34
                ctx.fill(Path(CGRect(x:x,y:278+y,width:Double(i%19+2),height:0.9)),
                         with:.color(light ? rgb(0xffda87).opacity(0.7) : .black.opacity(0.17)))
            }
            for layer in 0..<5 {
                let color = rgb([0xd34754,0xa43351,0x702243,0x401936,0x1d1127][layer])
                for side in [false,true] {
                    var ridge = Path()
                    let reach = [166,135,122,104,91][layer] + (side ? 6 : -7)
                    let base = [277,277,289,309,338][layer]
                    ridge.move(to:CGPoint(x:side ? w : 0,y:Double(base)))
                    for i in 0...reach {
                        let x = side ? w-Double(i) : Double(i)
                        let t = Double(i)/Double(reach)
                        let phase = Double(layer*4+(side ? 7 : 0))
                        let slope = 64 + 14*cos(t*9+phase) + 6*sin(t*26+phase) + 2*sin(t*70+phase)
                        let y = Double(base)-(1-t)*slope
                        ridge.addLine(to:CGPoint(x:x,y:y))
                        if layer >= 3 && i%3 == 0 {
                            let h = (1-t)*Double(8+i*37%21)*Double(layer-2)
                            var pine = Path()
                            for j in 0...3 {
                                let a = y-h+Double(j)*h*0.19
                                let b = h*Double(j+2)*0.021
                                pine.move(to:CGPoint(x:x,y:a))
                                pine.addLine(to:CGPoint(x:x-b,y:a+h*0.46))
                                pine.addLine(to:CGPoint(x:x+b,y:a+h*0.46))
                                pine.closeSubpath()
                            }
                            ctx.fill(pine,with:.color(color))
                        }
                    }
                    ridge.closeSubpath()
                    ctx.fill(ridge,with:.color(color))
                }
            }
            ctx.fill(Path(CGRect(x:0,y:300,width:w,height:size.height-300)), with:.linearGradient(
                Gradient(colors:[rgb(0x1d1127).opacity(0),rgb(0x1d1127),rgb(0x100e17)]),
                startPoint:CGPoint(x:0,y:300),endPoint:CGPoint(x:0,y:374)))
        }
    }
}

struct IslandArt: View {
    let alerts: Bool
    @Environment(\.accessibilityReduceMotion) var reduced
    var body: some View {
        ZStack {
            Coast().drawingGroup()
            VStack(spacing: 0) {
                HStack(spacing: 10) {
                    Image(systemName: alerts ? "checkmark.circle.fill" : "music.note")
                        .font(.system(size: 18,weight:.bold))
                        .foregroundStyle(alerts ? Color.mint : Color.pink)
                    if alerts {
                        Text("Task finished").font(.system(size:13,weight:.semibold))
                    } else {
                        Spacer()
                        TimelineView(.animation(minimumInterval: 1/20, paused: reduced)) { time in
                            HStack(spacing: 2.5) {
                                ForEach(0..<7) { i in
                                    let t = reduced ? 0 : time.date.timeIntervalSinceReferenceDate
                                    Capsule().fill(.pink).frame(width: 3,height: 5+abs(sin(t*4+Double(i)*1.2))*14)
                                }
                            }.frame(height: 22)
                        }
                    }
                }.padding(.horizontal,17).frame(width: alerts ? 151 : 124,height: 44)
                    .background(.black,in:Capsule()).overlay(Capsule().stroke(.white.opacity(0.19)))
                    .shadow(color:.black.opacity(0.4), radius:12,y:6).padding(.top,91)
                    .accessibilityHidden(true)
                Spacer()
                Text("Blood Island").font(.system(size:32,weight:.bold)).tracking(-1)
                Text(alerts ? "Change these options anytime in\nSettings → Set up…" : "Hover at the top center of your\nscreen to open the island.")
                    .font(.system(size:14)).lineSpacing(3).foregroundStyle(.white.opacity(0.78))
                    .multilineTextAlignment(.center).padding(.top,10).padding(.bottom,43)
            }
        }.frame(width:300,height:500).clipped()
    }
}
