import 'package:PiliPlus/grpc/bilibili/dagw/component/avatar/common.pb.dart';
import 'package:PiliPlus/grpc/bilibili/dagw/component/avatar/v1.pb.dart';
import 'package:flutter_test/flutter_test.dart';

/// Extracts the avatar URL from a [BasicLayerResource], matching the logic in
/// [WhisperSessionItem.build] (lib/pages/whisper/widgets/item.dart).
String extractAvatarUrl(BasicLayerResource resource) {
  return resource.hasResImage()
      ? resource.resImage.imageSrc.remote.url
      : resource.hasResAnimation()
          ? resource.resAnimation.webpSrc.remote.url
          : resource.resNativeDraw.drawSrc.remote.url;
}

void main() {
  group('WhisperSessionItem avatar extraction', () {
    test('returns ResImage URL when resource has ResImage', () {
      const expected = 'https://example.com/avatar.jpg';
      final resource = BasicLayerResource(
        resImage: ResImage(
          imageSrc: ResourceSource(
            remote: RemoteRes(url: expected),
          ),
        ),
      );

      expect(resource.hasResImage(), isTrue);
      expect(extractAvatarUrl(resource), expected);
    });

    test('returns ResAnimation URL when resource has ResAnimation', () {
      const expected = 'https://example.com/avatar.webp';
      final resource = BasicLayerResource(
        resAnimation: ResAnimation(
          webpSrc: ResourceSource(
            remote: RemoteRes(url: expected),
          ),
        ),
      );

      expect(resource.hasResImage(), isFalse);
      expect(resource.hasResAnimation(), isTrue);
      expect(extractAvatarUrl(resource), expected);
    });

    test('returns ResNativeDraw URL when resource has ResNativeDraw', () {
      const expected = 'https://example.com/avatar_draw.png';
      final resource = BasicLayerResource(
        resNativeDraw: ResNativeDraw(
          drawSrc: ResourceSource(
            remote: RemoteRes(url: expected),
          ),
        ),
      );

      expect(resource.hasResImage(), isFalse);
      expect(resource.hasResAnimation(), isFalse);
      expect(resource.hasResNativeDraw(), isTrue);
      expect(extractAvatarUrl(resource), expected);
    });

    test('ResImage takes priority over ResAnimation (oneof behavior)', () {
      final resource = BasicLayerResource(
        resImage: ResImage(
          imageSrc: ResourceSource(
            remote: RemoteRes(url: 'https://example.com/image.jpg'),
          ),
        ),
      );
      // In protobuf oneofs, setting resImage clears any previously set payload.
      // Verify the extraction logic favors ResImage when present.
      expect(resource.hasResImage(), isTrue);
      expect(
        extractAvatarUrl(resource),
        'https://example.com/image.jpg',
      );
    });

    test('avatar URL is accessible through full avatar layer chain', () {
      const expected = 'https://example.com/full_chain.jpg';
      final avatarItem = AvatarItem(
        fallbackLayers: LayerGroup(
          layers: [
            Layer(
              resource: BasicLayerResource(
                resImage: ResImage(
                  imageSrc: ResourceSource(
                    remote: RemoteRes(url: expected),
                  ),
                ),
              ),
            ),
          ],
        ),
      );

      final resource =
          avatarItem.fallbackLayers.layers.first.resource;
      expect(extractAvatarUrl(resource), expected);
    });

    test(
        'avatar URL via full chain with ResAnimation',
        () {
      const expected = 'https://example.com/full_chain.webp';
      final avatarItem = AvatarItem(
        fallbackLayers: LayerGroup(
          layers: [
            Layer(
              resource: BasicLayerResource(
                resAnimation: ResAnimation(
                  webpSrc: ResourceSource(
                    remote: RemoteRes(url: expected),
                  ),
                ),
              ),
            ),
          ],
        ),
      );

      final resource =
          avatarItem.fallbackLayers.layers.first.resource;
      expect(resource.hasResImage(), isFalse);
      expect(resource.hasResAnimation(), isTrue);
      expect(extractAvatarUrl(resource), expected);
    });

    test(
        'avatar URL via full chain with ResNativeDraw',
        () {
      const expected = 'https://example.com/full_chain_draw.png';
      final avatarItem = AvatarItem(
        fallbackLayers: LayerGroup(
          layers: [
            Layer(
              resource: BasicLayerResource(
                resNativeDraw: ResNativeDraw(
                  drawSrc: ResourceSource(
                    remote: RemoteRes(url: expected),
                  ),
                ),
              ),
            ),
          ],
        ),
      );

      final resource =
          avatarItem.fallbackLayers.layers.first.resource;
      expect(resource.hasResImage(), isFalse);
      expect(resource.hasResAnimation(), isFalse);
      expect(resource.hasResNativeDraw(), isTrue);
      expect(extractAvatarUrl(resource), expected);
    });
  });
}
