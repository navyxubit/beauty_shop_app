import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
    
    configureWindowSize()
  }
  
  private func configureWindowSize() {
    guard let screen = NSScreen.main else { return }
    
    let screenFrame = screen.visibleFrame
    let windowWidth = screenFrame.width * 0.9
    let windowHeight = screenFrame.height * 0.9
    
    let minWidth: CGFloat = 375
    let minHeight: CGFloat = 600
    
    let targetWidth = max(windowWidth, minWidth)
    let targetHeight = max(windowHeight, minHeight)
    
    let x = screenFrame.origin.x + (screenFrame.width - targetWidth) / 2
    let y = screenFrame.origin.y + (screenFrame.height - targetHeight) / 2
    
    let windowFrame = NSRect(x: x, y: y, width: targetWidth, height: targetHeight)
    
    setFrame(windowFrame, display: true, animate: true)
    
    minSize = NSSize(width: minWidth, height: minHeight)
  }
}
