import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()

    // Definir tamanho inicial da janela para acomodar todo o conteúdo
    let windowWidth: CGFloat = 900
    let windowHeight: CGFloat = 950

    // Centralizar janela na tela
    if let screen = NSScreen.main {
      let screenFrame = screen.visibleFrame
      let x = screenFrame.midX - windowWidth / 2
      let y = screenFrame.midY - windowHeight / 2

      let newFrame = NSRect(x: x, y: y, width: windowWidth, height: windowHeight)
      self.setFrame(newFrame, display: true)
    } else {
      // Fallback se não conseguir obter a tela principal
      let newFrame = NSRect(x: 100, y: 100, width: windowWidth, height: windowHeight)
      self.setFrame(newFrame, display: true)
    }

    // Definir tamanho mínimo da janela
    self.minSize = NSSize(width: 800, height: 850)

    self.contentViewController = flutterViewController

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
  }
}
