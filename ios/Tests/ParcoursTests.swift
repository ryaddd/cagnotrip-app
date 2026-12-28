import XCTest

final class ParcoursTests: XCTestCase {
    let app = XCUIApplication()

    func capture(_ nom: String) {
        let image = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        image.name = nom
        image.lifetime = .keepAlways
        add(image)
    }

    func texte(_ debut: String) -> XCUIElement {
        app.webViews.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", debut)).firstMatch
    }

    override func setUp() {
        continueAfterFailure = false
        app.launch()
    }

    func testVoirUnSejour() {
        XCTAssertTrue(texte("Ton budget, ton envie").waitForExistence(timeout: 60), "la page ne s'affiche pas")
        sleep(2)
        capture("1-accueil")
        app.webViews.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Voir les'")).firstMatch.tap()
        sleep(2)
        capture("2-destinations")
        app.webViews.links["Mon séjour prêt à vivre, 5 €"].firstMatch.tap()
        XCTAssertTrue(texte("Ton programme est prêt").waitForExistence(timeout: 10), "la page du séjour ne s'ouvre pas")
        capture("3-sejour")
        app.webViews.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Débloquer'")).firstMatch.tap()
        XCTAssertTrue(texte("Le programme complet arrive").waitForExistence(timeout: 10), "le bouton Débloquer ne répond pas")
        capture("4-debloquer")
        app.webViews.links["Retour à Cagnotrip"].firstMatch.tap()
        XCTAssertTrue(texte("Ton budget, ton envie").waitForExistence(timeout: 10), "le retour ne marche pas")
    }

    func testReserverOuvreSafari() {
        let lien = app.webViews.links.matching(NSPredicate(format: "label BEGINSWITH 'Chercher un hôtel'")).firstMatch
        XCTAssertTrue(lien.waitForExistence(timeout: 60))
        lien.tap()
        XCTAssertTrue(XCUIApplication(bundleIdentifier: "com.apple.mobilesafari").wait(for: .runningForeground, timeout: 30), "Safari ne s'ouvre pas")
        let quitte = expectation(for: NSPredicate { _, _ in self.app.state != .runningForeground }, evaluatedWith: nil)
        wait(for: [quitte], timeout: 15)
        capture("5-safari")
    }
}
