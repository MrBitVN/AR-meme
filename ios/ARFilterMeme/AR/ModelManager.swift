import Foundation
import RealityKit
import UIKit
import Combine

class ModelManager {
    static let shared = ModelManager()

    private var modelCache: [String: ModelEntity] = [:]
    private var cancellables = Set<AnyCancellable>()
    private let queue = DispatchQueue(label: "com.antigravity.arfiltermeme.modelcache", qos: .userInitiated)

    private init() {}

    func preloadAll(characters: [MemeCharacter]) {
        for char in characters {
            preloadModel(for: char)
        }
    }

    func preloadModel(for character: MemeCharacter) {
        if modelCache[character.modelName] != nil { return }

        // Attempt loading USDZ from Bundle
        if let url = Bundle.main.url(forResource: character.modelName, withExtension: "usdz") {
            do {
                let loaded = try Entity.load(contentsOf: url)
                let wrapper = normalizeAndWrap(loaded, for: character)
                modelCache[character.modelName] = wrapper
                print("[ARDEBUG] Successfully preloaded USDZ via Entity.load: \(character.displayName)")
                return
            } catch {
                print("[ARDEBUG] Entity.load failed for \(character.modelName): \(error), trying Entity.loadModel...")
            }

            do {
                let entity = try Entity.loadModel(contentsOf: url)
                let wrapper = normalizeAndWrap(entity, for: character)
                modelCache[character.modelName] = wrapper
                print("[ARDEBUG] Successfully preloaded USDZ via Entity.loadModel: \(character.displayName)")
                return
            } catch {
                print("[ARDEBUG] Entity.loadModel also failed for \(character.modelName): \(error)")
            }
        } else {
            print("[ARDEBUG] USDZ file not found in Bundle for: \(character.modelName)")
        }

        // Procedural fallback model: ensures 0 crashes when USDZ is not found
        let fallback = createFallbackEntity(for: character)
        modelCache[character.modelName] = fallback
        print("[ARDEBUG] Created procedural fallback ModelEntity for: \(character.displayName)")
    }

    private func normalizeAndWrap(_ loaded: Entity, for character: MemeCharacter) -> ModelEntity {
        let wrapper = ModelEntity()
        loaded.scale = SIMD3<Float>(repeating: 1.0)
        loaded.position = .zero

        let bounds = loaded.visualBounds(relativeTo: nil)
        let extents = bounds.extents
        let maxDim = max(extents.x, max(extents.y, extents.z))

        if maxDim > 0.0001 {
            let normScale = character.defaultScale / maxDim
            loaded.scale = SIMD3<Float>(repeating: normScale)
            loaded.position = SIMD3<Float>(
                -bounds.center.x * normScale,
                -bounds.min.y * normScale,
                -bounds.center.z * normScale
            )
            print("[ARDEBUG] Normalized \(character.modelName): rawMaxDim=\(maxDim), normScale=\(normScale)")
        } else {
            loaded.scale = SIMD3<Float>(repeating: character.defaultScale)
            print("[ARDEBUG] Warning: zero bounds for \(character.modelName), using defaultScale=\(character.defaultScale)")
        }

        wrapper.addChild(loaded)
        wrapper.generateCollisionShapes(recursive: true)
        wrapper.scale = SIMD3<Float>(repeating: 1.0)
        playAllAnimations(on: wrapper)
        return wrapper
    }

    func getModelInstance(for character: MemeCharacter) -> ModelEntity {
        if let cached = modelCache[character.modelName] {
            let cloned = cached.clone(recursive: true)
            playAllAnimations(on: cloned)
            return cloned
        }

        preloadModel(for: character)
        if let cached = modelCache[character.modelName] {
            let cloned = cached.clone(recursive: true)
            playAllAnimations(on: cloned)
            return cloned
        }

        let fallback = createFallbackEntity(for: character)
        return fallback.clone(recursive: true)
    }

    private func playAllAnimations(on entity: Entity) {
        for anim in entity.availableAnimations {
            entity.playAnimation(anim.repeat())
        }
        for child in entity.children {
            playAllAnimations(on: child)
        }
    }

    private func createFallbackEntity(for character: MemeCharacter) -> ModelEntity {
        let mesh = MeshResource.generateBox(size: [0.25, 0.35, 0.25])
        var material = SimpleMaterial()
        material.color = .init(tint: UIColor(character.themeColor))
        material.roughness = .init(floatLiteral: 0.3)
        material.metallic = .init(floatLiteral: 0.1)
        
        let entity = ModelEntity(mesh: mesh, materials: [material])
        entity.generateCollisionShapes(recursive: true)
        entity.scale = SIMD3<Float>(repeating: 1.0)
        return entity
    }
}
