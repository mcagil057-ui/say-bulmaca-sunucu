// Sayı Bulmaca — iPhone kabuğu.
//
// Android'deki APK'nın (android/MainActivity.java) aynısı: oyunun kendisi
// sunucudaki web sayfası, bu uygulama onu tam ekran açar. Site güncellenince
// uygulamayı yeniden kurmak gerekmez.
//
// Sayfa Android için yazılmış `window.SBAndroid` köprüsünü kullanıyor
// (paylas, cihazNo). Sitede değişiklik gerekmesin diye iPhone'da da aynı
// adla, aynı iki işlevi sağlıyoruz.

import UIKit
import WebKit
import Security

let ADRES = URL(string: "https://sayi-bulmaca-u4e8.onrender.com/")!

@main
final class Uygulama: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let w = UIWindow(frame: UIScreen.main.bounds)
        w.rootViewController = OyunEkrani()
        w.makeKeyAndVisible()
        window = w
        return true
    }
}

final class OyunEkrani: UIViewController, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler {

    static let arka = UIColor(red: 0xF7 / 255.0, green: 0xF5 / 255.0, blue: 0xEE / 255.0, alpha: 1)
    static let yazi = UIColor(red: 0x23 / 255.0, green: 0x26 / 255.0, blue: 0x2B / 255.0, alpha: 1)
    static let soluk = UIColor(red: 0x6D / 255.0, green: 0x6A / 255.0, blue: 0x62 / 255.0, alpha: 1)
    static let vurgu = UIColor(red: 0x1F / 255.0, green: 0x4F / 255.0, blue: 0xB5 / 255.0, alpha: 1)

    private var web: WKWebView!
    private let perde = UIStackView()
    private let cark = UIActivityIndicatorView(style: .large)
    private let durum = UILabel()
    private let tekrar = UIButton(type: .system)
    private var yuklemeNo = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Self.arka

        let ayar = WKWebViewConfiguration()
        ayar.allowsInlineMediaPlayback = true
        ayar.mediaTypesRequiringUserActionForPlayback = []   // oyun sesleri (Web Audio)
        ayar.websiteDataStore = .default()                   // ad, oda, ayarlar localStorage'da kalıcı
        let kopru = """
        window.SBAndroid = {
          paylas: function (m) { window.webkit.messageHandlers.paylas.postMessage(String(m)); },
          cihazNo: function () { return "\(CihazKimligi.al())"; }
        };
        """
        ayar.userContentController.addUserScript(
            WKUserScript(source: kopru, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        ayar.userContentController.add(self, name: "paylas")

        web = WKWebView(frame: .zero, configuration: ayar)
        web.navigationDelegate = self
        web.uiDelegate = self
        web.isOpaque = false
        web.backgroundColor = Self.arka
        web.scrollView.backgroundColor = Self.arka
        // Sayfa viewport-fit=cover + env(safe-area-inset-*) ile çentiği kendisi hesaplıyor.
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.scrollView.bounces = false
        web.allowsBackForwardNavigationGestures = true
        web.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(web)

        perdeyiKur()

        NSLayoutConstraint.activate([
            web.topAnchor.constraint(equalTo: view.topAnchor),
            web.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            web.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            web.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
        yukle()
    }

    // MARK: Yükleniyor / hata perdesi

    private func perdeyiKur() {
        let kap = UIView()
        kap.backgroundColor = Self.arka
        kap.translatesAutoresizingMaskIntoConstraints = false
        kap.tag = 7
        view.addSubview(kap)

        let baslik = UILabel()
        baslik.text = "Sayı Bulmaca"
        baslik.font = .systemFont(ofSize: 32, weight: .bold)
        baslik.textColor = Self.yazi
        baslik.textAlignment = .center

        cark.color = Self.soluk

        durum.font = .systemFont(ofSize: 16)
        durum.textColor = Self.soluk
        durum.textAlignment = .center
        durum.numberOfLines = 0

        tekrar.setTitle("Tekrar dene", for: .normal)
        tekrar.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        tekrar.setTitleColor(.white, for: .normal)
        tekrar.backgroundColor = Self.vurgu
        tekrar.layer.cornerRadius = 12
        tekrar.heightAnchor.constraint(equalToConstant: 50).isActive = true
        tekrar.addTarget(self, action: #selector(yukle), for: .touchUpInside)

        perde.axis = .vertical
        perde.alignment = .fill
        perde.spacing = 20
        perde.translatesAutoresizingMaskIntoConstraints = false
        [baslik, cark, durum, tekrar].forEach { perde.addArrangedSubview($0) }
        kap.addSubview(perde)

        NSLayoutConstraint.activate([
            kap.topAnchor.constraint(equalTo: view.topAnchor),
            kap.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            kap.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            kap.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            perde.centerYAnchor.constraint(equalTo: kap.centerYAnchor),
            perde.leadingAnchor.constraint(equalTo: kap.leadingAnchor, constant: 32),
            perde.trailingAnchor.constraint(equalTo: kap.trailingAnchor, constant: -32),
        ])
    }

    private var perdeKap: UIView? { view.viewWithTag(7) }

    @objc private func yukle() {
        yuklemeNo += 1
        let no = yuklemeNo
        perdeKap?.isHidden = false
        cark.startAnimating()
        cark.isHidden = false
        tekrar.isHidden = true
        durum.text = "Yükleniyor…"
        // Ücretsiz sunucu boştayken uyuyor: birkaç saniyede açılmadıysa kullanıcı beklesin.
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) { [weak self] in
            guard let s = self, s.yuklemeNo == no, s.perdeKap?.isHidden == false, s.tekrar.isHidden else { return }
            s.durum.text = "Sunucu uyanıyor…\nİlk açılış 1 dakikayı bulabilir."
        }
        var istek = URLRequest(url: ADRES)
        istek.timeoutInterval = 90
        web.load(istek)
    }

    private func hata(_ metin: String) {
        perdeKap?.isHidden = false
        cark.stopAnimating()
        cark.isHidden = true
        tekrar.isHidden = false
        durum.text = metin
    }

    // MARK: Gezinme

    private func bizim(_ url: URL?) -> Bool {
        guard let url = url else { return false }
        if ["about", "blob", "data"].contains(url.scheme ?? "") { return true }
        return url.host == ADRES.host
    }

    func webView(_ webView: WKWebView, decidePolicyFor eylem: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        let url = eylem.request.url
        let anaCerceve = eylem.targetFrame?.isMainFrame ?? true
        if !anaCerceve || bizim(url) {
            decisionHandler(.allow)
            return
        }
        // Başka siteler (WhatsApp, GitHub...) Safari'de ya da kendi uygulamasında açılsın.
        if let url = url { UIApplication.shared.open(url) }
        decisionHandler(.cancel)
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        if tekrar.isHidden {
            cark.stopAnimating()
            perdeKap?.isHidden = true
        }
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        hataGoster(error)
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        hataGoster(error)
    }

    private func hataGoster(_ error: Error) {
        let e = error as NSError
        if e.domain == NSURLErrorDomain && e.code == NSURLErrorCancelled { return }
        hata("Sunucuya ulaşılamadı.\nİnternet bağlantını kontrol et.\n(\(e.localizedDescription))")
    }

    // iOS sayfanın işlemini bellek için kapatırsa beyaz ekranda kalmasın.
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        yukle()
    }

    // target="_blank" / window.open
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                 for eylem: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let url = eylem.request.url {
            if bizim(url) { webView.load(eylem.request) } else { UIApplication.shared.open(url) }
        }
        return nil
    }

    // MARK: alert / confirm / prompt
    // WKWebView bunları kendiliğinden göstermiyor; yoksa "Pes et", "Çık" düğmeleri tepkisiz kalır.

    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
        let a = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        a.addAction(UIAlertAction(title: "Tamam", style: .default) { _ in completionHandler() })
        sun(a, yoksa: completionHandler)
    }

    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
        let a = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        a.addAction(UIAlertAction(title: "Vazgeç", style: .cancel) { _ in completionHandler(false) })
        a.addAction(UIAlertAction(title: "Evet", style: .default) { _ in completionHandler(true) })
        sun(a, yoksa: { completionHandler(false) })
    }

    func webView(_ webView: WKWebView, runJavaScriptTextInputPanelWithPrompt prompt: String,
                 defaultText: String?, initiatedByFrame frame: WKFrameInfo,
                 completionHandler: @escaping (String?) -> Void) {
        let a = UIAlertController(title: nil, message: prompt, preferredStyle: .alert)
        a.addTextField { $0.text = defaultText }
        a.addAction(UIAlertAction(title: "Vazgeç", style: .cancel) { _ in completionHandler(nil) })
        a.addAction(UIAlertAction(title: "Tamam", style: .default) { _ in completionHandler(a.textFields?.first?.text) })
        sun(a, yoksa: { completionHandler(nil) })
    }

    private func sun(_ a: UIViewController, yoksa: @escaping () -> Void) {
        guard presentedViewController == nil else { yoksa(); return }
        present(a, animated: true)
    }

    // MARK: Köprü: paylaş

    func userContentController(_ uc: WKUserContentController, didReceive mesaj: WKScriptMessage) {
        guard mesaj.name == "paylas", let metin = mesaj.body as? String else { return }
        let p = UIActivityViewController(activityItems: [metin], applicationActivities: nil)
        if let pop = p.popoverPresentationController {   // iPad
            pop.sourceView = view
            pop.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 0, height: 0)
            pop.permittedArrowDirections = []
        }
        guard presentedViewController == nil else { return }
        present(p, animated: true)
    }
}

/// Android'deki ANDROID_ID'nin karşılığı: uygulama silinip yeniden kurulsa da
/// aynı kalsın diye Anahtar Zinciri'nde (Keychain) saklanan rastgele kimlik.
/// Sunucu "bir cihazda 14 gün tek hesap" kuralı için kullanıyor.
enum CihazKimligi {
    private static let hizmet = "sayibulmaca.cihaz"
    private static let hesap = "no"
    private static var bellekte: String?

    static func al() -> String {
        if let k = bellekte { return k }
        let sorgu: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: hizmet,
            kSecAttrAccount as String: hesap,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var sonuc: AnyObject?
        if SecItemCopyMatching(sorgu as CFDictionary, &sonuc) == errSecSuccess,
           let d = sonuc as? Data, let s = String(data: d, encoding: .utf8), !s.isEmpty {
            bellekte = s
            return s
        }
        if let s = UserDefaults.standard.string(forKey: hizmet), !s.isEmpty {
            bellekte = s
            return s
        }
        let yeni = "ios-" + UUID().uuidString.lowercased()
        let ekle: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: hizmet,
            kSecAttrAccount as String: hesap,
            kSecValueData as String: Data(yeni.utf8),
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
        ]
        if SecItemAdd(ekle as CFDictionary, nil) != errSecSuccess {
            UserDefaults.standard.set(yeni, forKey: hizmet)   // Anahtar Zinciri kapalıysa yedek
        }
        bellekte = yeni
        return yeni
    }
}
