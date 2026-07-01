import Foundation
import StoreKit

struct CreditPack {
    let amount: Int
    let productIdentifier: String?
    let fallbackPrice: String
}

@MainActor
final class CreditStore {
    static let shared = CreditStore()

    static let packs: [CreditPack] = [
        CreditPack(amount: 400, productIdentifier: "lwfwuhecttplsket", fallbackPrice: "$0.99"),
        CreditPack(amount: 800, productIdentifier: "pomdvvvkzxmowehe", fallbackPrice: "$1.99"),
        CreditPack(amount: 2450, productIdentifier: "vjajdaesfpizfuob", fallbackPrice: "$4.99"),
        CreditPack(amount: 2940, productIdentifier: "hlbcccgsjsloakbs", fallbackPrice: "$5.99"),
        CreditPack(amount: 4900, productIdentifier: "uznnmupueaeqbqia", fallbackPrice: "$9.99"),
        CreditPack(amount: 8330, productIdentifier: "ouvracmzqxunfzew", fallbackPrice: "$16.99"),
        CreditPack(amount: 9800, productIdentifier: "jtmotpewolfwglbq", fallbackPrice: "$19.99"),
        CreditPack(amount: 24500, productIdentifier: "vsgpwsdxsczgjekf", fallbackPrice: "$49.99"),
        CreditPack(amount: 44100, productIdentifier: "tjzxijtqzrlnatbf", fallbackPrice: "$89.99"),
        CreditPack(amount: 49000, productIdentifier: "qobhwxinggnbcgcn", fallbackPrice: "$99.99")
    ]

    private var productsByIdentifier: [String: Product] = [:]
    private var updatesTask: Task<Void, Never>?
    private var creditedTransactionIdentifiers: Set<String> {
        get { Set(UserDefaults.standard.stringArray(forKey: Self.creditedTransactionStorageKey) ?? []) }
        set { UserDefaults.standard.set(Array(newValue), forKey: Self.creditedTransactionStorageKey) }
    }

    private static let creditedTransactionStorageKey = "creditedStoreTransactionIdentifiers"

    private init() {
        updatesTask = observeTransactions()
    }

    deinit {
        updatesTask?.cancel()
    }

    func start() {
        _ = updatesTask
    }

    func localizedPrice(for pack: CreditPack) async -> String {
        if let product = await product(for: pack) {
            return product.displayPrice
        }
        return pack.fallbackPrice
    }

    func acquire(pack: CreditPack) async -> Result<Int, CreditStoreError> {
        guard pack.productIdentifier != nil else {
            return .failure(.missingProduct)
        }

        guard StoreKit.AppStore.canMakePayments else {
            return .failure(.notAllowed)
        }

        guard let product = await product(for: pack) else {
            return .failure(.missingProduct)
        }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try verified(verification)
                applyCreditIfNeeded(pack: pack, transaction: transaction)
                await transaction.finish()
                return .success(pack.amount)
            case .userCancelled:
                return .failure(.cancelled)
            case .pending:
                return .failure(.pending)
            @unknown default:
                return .failure(.unknown)
            }
        } catch {
            return .failure(.failed)
        }
    }

    private func product(for pack: CreditPack) async -> Product? {
        guard let productIdentifier = pack.productIdentifier else {
            return nil
        }

        if let product = productsByIdentifier[productIdentifier] {
            return product
        }

        do {
            let products = try await Product.products(for: Self.packs.compactMap(\.productIdentifier))
            productsByIdentifier = Dictionary(uniqueKeysWithValues: products.map { ($0.id, $0) })
            return productsByIdentifier[productIdentifier]
        } catch {
            return nil
        }
    }

    private func observeTransactions() -> Task<Void, Never> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                guard let self else { return }
                await self.handle(transactionResult: result)
            }
        }
    }

    private func handle(transactionResult result: VerificationResult<Transaction>) async {
        guard let transaction = try? verified(result),
              let pack = Self.packs.first(where: { $0.productIdentifier == transaction.productID }) else {
            return
        }

        applyCreditIfNeeded(pack: pack, transaction: transaction)
        await transaction.finish()
    }

    private func applyCreditIfNeeded(pack: CreditPack, transaction: Transaction) {
        let identifier = String(transaction.id)
        var creditedIdentifiers = creditedTransactionIdentifiers
        guard !creditedIdentifiers.contains(identifier) else { return }
        creditedIdentifiers.insert(identifier)
        creditedTransactionIdentifiers = creditedIdentifiers
        AppState.shared.addWalletBalance(pack.amount)
    }

    private func verified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .verified(let safe):
            return safe
        case .unverified:
            throw CreditStoreError.unverified
        }
    }
}

enum CreditStoreError: Error {
    case cancelled
    case failed
    case missingProduct
    case notAllowed
    case pending
    case unverified
    case unknown

    var message: String {
        switch self {
        case .cancelled:
            return "Purchase cancelled."
        case .failed:
            return "Purchase failed. Please try again."
        case .missingProduct:
            return "Purchase item is not configured."
        case .notAllowed:
            return "Purchases are not allowed on this device."
        case .pending:
            return "Purchase is pending approval."
        case .unverified:
            return "Purchase could not be verified."
        case .unknown:
            return "Purchase is unavailable."
        }
    }
}
