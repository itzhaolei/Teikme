import Foundation
import StoreKit

struct CreditPack {
    let amount: Int
    let productIdentifier: String
    let fallbackPrice: String
}

@MainActor
final class CreditStore {
    static let shared = CreditStore()

    static let packs: [CreditPack] = [
        CreditPack(amount: 400, productIdentifier: "com.teikme.credit.400", fallbackPrice: "$0.99"),
        CreditPack(amount: 800, productIdentifier: "com.teikme.credit.800", fallbackPrice: "$1.99"),
        CreditPack(amount: 2450, productIdentifier: "com.teikme.credit.2450", fallbackPrice: "$4.99"),
        CreditPack(amount: 2940, productIdentifier: "com.teikme.credit.2940", fallbackPrice: "$5.99"),
        CreditPack(amount: 4900, productIdentifier: "com.teikme.credit.4900", fallbackPrice: "$9.99"),
        CreditPack(amount: 8330, productIdentifier: "com.teikme.credit.8330", fallbackPrice: "$16.99"),
        CreditPack(amount: 9800, productIdentifier: "com.teikme.credit.9800", fallbackPrice: "$19.99"),
        CreditPack(amount: 24500, productIdentifier: "com.teikme.credit.24500", fallbackPrice: "$49.99"),
        CreditPack(amount: 44100, productIdentifier: "com.teikme.credit.44100", fallbackPrice: "$89.99"),
        CreditPack(amount: 49000, productIdentifier: "com.teikme.credit.49000", fallbackPrice: "$99.99")
    ]

    private var productsByIdentifier: [String: Product] = [:]
    private var updatesTask: Task<Void, Never>?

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
                AppState.shared.addWalletBalance(pack.amount)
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
        if let product = productsByIdentifier[pack.productIdentifier] {
            return product
        }

        do {
            let products = try await Product.products(for: Self.packs.map(\.productIdentifier))
            productsByIdentifier = Dictionary(uniqueKeysWithValues: products.map { ($0.id, $0) })
            return productsByIdentifier[pack.productIdentifier]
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

        await MainActor.run {
            AppState.shared.addWalletBalance(pack.amount)
        }
        await transaction.finish()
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
            return "Purchase item is not configured. Please try again later."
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
