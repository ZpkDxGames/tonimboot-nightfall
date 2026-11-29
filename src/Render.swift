import AppKit
import CoreGraphics
import CoreText
import ImageIO
import UniformTypeIdentifiers

let output = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let cs = CGColorSpace(name: CGColorSpace.sRGB)!
func color(_ h: UInt32, _ a: CGFloat = 1) -> CGColor {
 CGColor(srgbRed:CGFloat((h >> 16) & 255)/255,green:CGFloat((h >> 8) & 255)/255,blue:CGFloat(h & 255)/255,alpha:a)
}
func make(_ w:Int,_ h:Int) -> CGContext {
 CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:0,space:cs,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
}
func png(_ c:CGContext,_ name:String) {
 let d=CGImageDestinationCreateWithURL(output.appendingPathComponent(name+".png") as CFURL, UTType.png.identifier as CFString, 1, nil)!
 CGImageDestinationAddImage(d,c.makeImage()!,nil)
 precondition(CGImageDestinationFinalize(d))
}
func gradient(_ c:CGContext,_ a:CGColor,_ b:CGColor,_ p:CGPoint,_ q:CGPoint) {
 c.drawLinearGradient(CGGradient(colorsSpace:cs,colors:[a,b] as CFArray,locations:[0,1])!,start:p,end:q,options:[.drawsBeforeStartLocation,.drawsAfterEndLocation])
}
func fill(_ c:CGContext,_ r:CGRect,_ col:CGColor) {c.setFillColor(col);c.fill(r)}
func round(_ c:CGContext,_ r:CGRect,_ rad:CGFloat,_ col:CGColor?,_ stroke:CGColor? = nil,_ width:CGFloat=1) {
 let p=CGPath(roundedRect:r,cornerWidth:rad,cornerHeight:rad,transform:nil)
 if let x=col {c.addPath(p);c.setFillColor(x);c.fillPath()}
 if let x=stroke {c.addPath(p);c.setStrokeColor(x);c.setLineWidth(width);c.strokePath()}
}
func path(_ c:CGContext,_ pts:[CGPoint],_ col:CGColor,_ width:CGFloat=1) {
 c.setStrokeColor(col);c.setLineWidth(width);c.setLineCap(.round);c.setLineJoin(.round);c.addLines(between:pts);c.strokePath()
}
func pt(_ x:CGFloat,_ y:CGFloat)->CGPoint{CGPoint(x:x,y:y)}
func label(_ c:CGContext,_ text:String,_ x:CGFloat,_ y:CGFloat,_ size:CGFloat,_ ink:CGColor,_ tracking:CGFloat=0,_ mono:Bool=false) {
 let font=CTFontCreateWithName((mono ? "Menlo-Regular" : "HelveticaNeue-Medium") as CFString,size,nil)
 let attrs:[NSAttributedString.Key:Any]=[NSAttributedString.Key(kCTFontAttributeName as String):font,NSAttributedString.Key(kCTForegroundColorAttributeName as String):ink,NSAttributedString.Key(kCTKernAttributeName as String):tracking]
 let line=CTLineCreateWithAttributedString(NSAttributedString(string:text,attributes:attrs))
 let w=CGFloat(CTLineGetTypographicBounds(line,nil,nil,nil))
 c.textPosition = pt(x-w/2,y);CTLineDraw(line,c)
}
func mountain(_ c:CGContext,_ pts:[CGPoint],_ hi:UInt32,_ lo:UInt32) {
 c.saveGState(); c.addLines(between:pts); c.addLine(to:pt(pts.last!.x,0));c.addLine(to:pt(pts[0].x,0));c.closePath();c.clip()
 gradient(c,color(hi),color(lo),pt(0,420),pt(0,0));c.restoreGState()
 path(c,pts,color(0x9bb7f5,0.19),1)
}
func background(_ c:CGContext) {
 gradient(c,color(0x050916),color(0x192648),pt(960,1080),pt(960,270))
 let halo=CGGradient(colorsSpace:cs,colors:[color(0x4464b7,0.28),color(0x335291,0)] as CFArray,locations:[0,1])!
 c.drawRadialGradient(halo,startCenter:pt(1140,486),startRadius:3,endCenter:pt(1080,486),endRadius:735,options:[])
 var seed:UInt64=0x71ac9
 func f()->CGFloat{seed=2862933555777941757 &* seed &+ 3037000493;return CGFloat(Double((seed >> 32) & 65535)/65535)}
 for _ in 0..<365 {
  let x=f()*1920, y=420+f()*660, v=f(), r=v>0.975 ? 1.7 : 0.45+v*0.55
  c.setFillColor(color(0xc4d6ff,0.10+0.34*v)); c.fillEllipse(in:CGRect(x:x,y:y,width:r*2,height:r*2))
 }
 mountain(c,[pt(0,192),pt(125,238),pt(274,374),pt(328,346),pt(392,392),pt(538,278),pt(664,314),pt(815,225),pt(1006,275),pt(1169,245),pt(1360,311),pt(1492,270),pt(1668,375),pt(1737,331),pt(1825,354),pt(1920,283)],0x30416b,0x08101f)
 mountain(c,[pt(0,180),pt(146,207),pt(297,155),pt(471,245),pt(547,215),pt(618,286),pt(687,224),pt(765,257),pt(890,184),pt(1106,199),pt(1306,157),pt(1514,236),pt(1620,204),pt(1809,278),pt(1920,234)],0x1b2a49,0x050a14)
 mountain(c,[pt(0,165),pt(143,132),pt(306,186),pt(505,106),pt(723,159),pt(922,81),pt(1113,122),pt(1260,92),pt(1484,172),pt(1665,120),pt(1810,171),pt(1920,134)],0x16243b,0x040810)
 path(c,[pt(934,844),pt(986,844)],color(0x92b2f4,0.75),1.6)
 label(c,"Nightfall | OS Selector",960,805,24,color(0xe7efff),1.85)
}
func power(_ c:CGContext,_ restart:Bool,_ ink:CGColor) {
 c.setStrokeColor(ink);c.setLineWidth(1.65);c.setLineCap(.round)
 c.addArc(center:pt(18,17.8),radius:6.6,startAngle:restart ? 0.15 : 2.27,endAngle:restart ? 5.54 : 7.15,clockwise:false)
 c.strokePath()
 if restart {path(c,[pt(23.9,14.2),pt(24.5,19.2),pt(19.4,18.8)],ink,1.65)}
 else {path(c,[pt(18,20.2),pt(18,26.1)],ink,1.65)}
}
func tile(_ c:CGContext,_ type:String) {
 let r=CGRect(x:14,y:14,width:100,height:100)
 let accent:UInt32=type=="Windows" ? 0x76b7ff : (type=="FirmwareSettings" ? 0xc5b8fb : 0xeef3ff)
 round(c,CGRect(x:12,y:9,width:104,height:105),25,color(0x000000,0.38))
 c.saveGState();c.addPath(CGPath(roundedRect:r,cornerWidth:23,cornerHeight:23,transform:nil));c.clip()
 gradient(c,color(0x2a3a5a),color(0x10192e),pt(20,114),pt(98,14)); c.restoreGState()
 round(c,r,23,nil,color(0x8ca6d8,0.63),1.5)
 path(c,[pt(38,111),pt(90,111)],color(0xd2e0fa,0.25),1.0)
 if type=="Windows" {
  round(c,CGRect(x:41,y:45,width:46,height:38),6,nil,color(accent),2.5)
  path(c,[pt(49,71),pt(56,64),pt(49,57)],color(accent),2.3)
  path(c,[pt(62,57),pt(76,57)],color(0xe3edff),2.3)
 } else if type=="FirmwareSettings" {
  var points=[CGPoint]()
  for i in 0..<32 {let a: CGFloat = CGFloat(i) * CGFloat.pi / 16.0; let quadrant = i % 4; let radius: CGFloat = (quadrant == 0 || quadrant == 3) ? 20.0 : 24.0; let x: CGFloat = 64.0 + cos(a) * radius; let y: CGFloat = 64.0 + sin(a) * radius; points.append(pt(x,y))}
  points.append(points[0]);path(c,points,color(accent),3)
  c.setStrokeColor(color(accent));c.setLineWidth(3);c.strokeEllipse(in:CGRect(x:54,y:54,width:20,height:20))
 } else {
  // Stylized desktop display, with a minimal two-tone horizon.
  round(c,CGRect(x:41,y:51,width:46,height:32),6,nil,color(accent),2.5)
  path(c,[pt(46,58),pt(56,67),pt(65,61),pt(76,72),pt(82,65)],color(0x8ebaff),2)
  path(c,[pt(64,50),pt(64,44),pt(52,44),pt(76,44)],color(accent),2.3)
 }
}
func asset(_ c:CGContext,_ name:String) {
 if ["Apple","Windows","HardDrive","FirmwareSettings"].contains(name){tile(c,name);return}
 if name=="Selected" {
  round(c,CGRect(x:7,y:7,width:130,height:130),29,color(0x345590,0.15),color(0xa7c7ff,0.80),2)
  return
 }
 if name=="BtnFocus" {
  round(c,CGRect(x:1.5,y:1.5,width:33,height:33),9,nil,color(0xa7c7ff,0.85),1.7);return
 }
 if name=="ShutDown" || name=="Restart" {
  round(c,CGRect(x:3,y:3,width:30,height:30),8,color(0x17243d),color(0x809ec9,0.7))
  power(c,name=="Restart",color(0xe4edff));return
 }
 round(c,CGRect(x:7,y:10,width:26,height:20),8,color(0x152541),color(0x87acf0,0.73))
 if name=="SetDefault" {path(c,[pt(15,20),pt(19,16),pt(26,24)],color(0xe7f0ff),1.6)}
 else {path(c,[pt(20,15),pt(20,25),pt(16,21),pt(20,25),pt(24,21)],color(0xe7f0ff),1.6)}
}
if CommandLine.arguments.count > 2 && CommandLine.arguments[2]=="preview" {
 let c=make(1920,1080);background(c)
 label(c,"Choose a startup disk",960,720,35,color(0xe8effb))
 for (x,n,l) in [(CGFloat(832),"Apple","macOS"),(CGFloat(1088),"Windows","Windows")] {
  c.saveGState();c.translateBy(x:x-72,y:455)
  if n=="Apple" {asset(c,"Selected")}
  c.translateBy(x:8,y:8);asset(c,n);c.restoreGState()
  label(c,l,x,421,20,color(0xe3edff))
 }
 c.saveGState();c.translateBy(x:812,y:365);asset(c,"Selector");c.restoreGState()
 for (x,n) in [(CGFloat(936),"ShutDown"),(CGFloat(984),"Restart")] {
  c.saveGState();c.translateBy(x:x-18,y:285);asset(c,n);c.restoreGState()
 }
 png(c,"Nightfall preview")
} else {
 let dims=["Apple":128,"HardDrive":128,"Windows":128,"FirmwareSettings":128,"Selected":144,"Selector":40,"SetDefault":40,"ShutDown":36,"Restart":36]
 for (n,k) in dims {
  for s in 1...2 {let c=make(k*s,k*s);c.scaleBy(x:CGFloat(s),y:CGFloat(s));asset(c,n);png(c,"\(n)-\(s)x")}
 }
 // Keep the background physically centred and available at both OpenCanopy scaling levels.
 let c=make(1920,1080);background(c);png(c,"Background")
}
