// Widget tests (inventory UI) and unit tests (recognition services).

import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:smart_grocery/models/produce_scan_result.dart';
import 'package:smart_grocery/services/recognition/barcode_scanner_service.dart';
import 'package:smart_grocery/services/recognition/edge_ml_service.dart';
import 'package:smart_grocery/services/recognition/gemini_vision_service.dart';
import 'package:smart_grocery/services/recognition/recognition_coordinator.dart';

import 'package:smart_grocery/features/inventory/domain/models/inventory_item.dart';
import 'package:smart_grocery/features/inventory/ui/widgets/inventory_item_card.dart';
import 'package:smart_grocery/features/inventory/ui/widgets/inventory_item_form.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class _FakeEdgeMlService extends EdgeMlService {
  ProduceScanResult? resultToReturn;
  Object? errorToThrow;

  @override
  Future<void> initialize() async {}

  @override
  Future<ProduceScanResult> classifyProduceImage(
    Uint8List rawImageBytes, {
    double confidenceThreshold = 0.75,
  }) async {
    if (errorToThrow != null) throw errorToThrow!;
    return resultToReturn!;
  }

  @override
  void dispose() {}
}

class _FakeGeminiVisionService extends GeminiVisionService {
  ProduceScanResult? resultToReturn;
  Object? errorToThrow;
  int callCount = 0;

  @override
  Future<ProduceScanResult> analyzeProduceImage(
    Uint8List imageBytes, {
    String mimeType = 'image/jpeg',
    double reviewThreshold = 0.75,
  }) async {
    callCount++;
    if (errorToThrow != null) throw errorToThrow!;
    return resultToReturn!;
  }
}

void main() {
  testWidgets(
    'Test that inventory card displays item information',
    (tester) async {
      // Set Item Information
      final item = InventoryItem(
        id: '42',
        name: 'Cheese',
        quantity: 9,
        location: StorageLocation.fridge,
        purchaseDate: DateTime.now(),
        expiryDate: DateTime.now().add(
          const Duration(days: 20),
        ),
        packageType: Package.item,
      );

      // Create Inventory Item Card with Item
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: InventoryItemCard(
              item: item,
            ),
          ),
        ),
      );

      // Check name
      expect(find.text('Cheese'), findsOneWidget);

      // Check quantity/location
      expect(
        find.text(item.displayQuantLocation),
        findsOneWidget,
      );

      // Check purchase date
      expect(
        find.text(item.displayPurchaseDate),
        findsOneWidget,
      );

      // Check expiry date
      expect(
        find.text(item.displayExpiryDate),
        findsOneWidget,
      );
    },
  );


  testWidgets(
    'Test for Validation Error when adding item with no name',
    (tester) async {

      // Setting up item details form
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InventoryItemForm(
              saveButtonName: 'Save Item',
              onSave: (_) {},
            ),
          ),
        ),
      );

      // Save the item
      await tester.tap(
        find.text('Save Item'),
      );

      // Rebuild widget
      await tester.pump();

      // Check if item name validation message appears
      expect(
        find.text('Item name is required'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Ensure Estimate Expiry Button Returns Date',
    (tester) async {

      // Setting up item details form
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InventoryItemForm(
              saveButtonName: 'Save Item',
              onSave: (_) {},
            ),
          ),
        ),
      );

      // Enter a grocery item name
      await tester.enterText(
        find.byType(TextField).first,
        'Pork Chop',
      );

      // Ensure date is initially unpopulated
      expect(
        find.textContaining('Expiry:'),
        findsNothing,
      );

      // Tap Estimate Expiry button
      await tester.tap(
        find.text('Estimate Expiry'),
      );

      // Rebuild widget
      await tester.pump();

      // Check that expiry appears
      expect(
        find.textContaining('Expiry:'),
        findsOneWidget,
      );
    },
  );

  group('ProduceScanResult Serialization & Normalization', () {
    test(
      'normalizes N/A ripeness to null and computes needsReview from threshold',
      () {
        final result = ProduceScanResult.fromJson(
          {
            'itemName': 'Apple',
            'category': 'Fruit',
            'confidence': 0.65,
            'ripeness': 'N/A',
            'estDaysUntilSpoil': 7,
            'alternatives': ['Pear', 'Peach'],
          },
          source: ScanSource.geminiCloud,
          confidenceThreshold: 0.75,
        );

        expect(result.itemName, 'Apple');
        expect(result.ripeness, isNull);
        expect(result.source, ScanSource.geminiCloud);
        expect(result.needsReview, isTrue);

        final roundTrip = ProduceScanResult.fromJson(result.toJson());
        expect(roundTrip.itemName, 'Apple');
        expect(roundTrip.needsReview, isTrue);
      },
    );
  });

  group('BarcodeScannerService Debounce Cooldown', () {
    test(
      'blocks duplicate barcode within cooldown window and allows new barcode',
      () {
        final service = BarcodeScannerService(
          scanCooldown: const Duration(seconds: 3),
        );

        const captureA = BarcodeCapture(
          barcodes: [
            Barcode(rawValue: '012345678905', format: BarcodeFormat.upcA),
          ],
        );
        const captureB = BarcodeCapture(
          barcodes: [
            Barcode(rawValue: '987654321098', format: BarcodeFormat.ean13),
          ],
        );

        // First scan locks in
        expect(service.processBarcodeCapture(captureA), '012345678905');
        // Immediate duplicate frame is ignored
        expect(service.processBarcodeCapture(captureA), isNull);
        // Different barcode locks in immediately
        expect(service.processBarcodeCapture(captureB), '987654321098');

        // Resetting cooldown allows scanning the same barcode again
        service.resetCooldown();
        expect(service.processBarcodeCapture(captureB), '987654321098');
      },
    );
  });

  group('RecognitionCoordinator Routing & Fallback', () {
    late _FakeEdgeMlService fakeEdge;
    late _FakeGeminiVisionService fakeGemini;
    late RecognitionCoordinator coordinator;
    final dummyBytes = Uint8List.fromList([1, 2, 3, 4]);

    setUp(() {
      fakeEdge = _FakeEdgeMlService();
      fakeGemini = _FakeGeminiVisionService();
      coordinator = RecognitionCoordinator(
        edgeMlService: fakeEdge,
        geminiService: fakeGemini,
        barcodeScanner: BarcodeScannerService(),
        confidenceThreshold: 0.75,
      );
    });

    test('returns fast Edge ML result without calling Cloud when confident and ripeness not required', () async {
      fakeEdge.resultToReturn = const ProduceScanResult(
        itemName: 'Banana',
        category: 'Fruit',
        confidence: 0.95,
        source: ScanSource.edgeMl,
        needsReview: false,
      );

      final result = await coordinator.scanProduce(
        dummyBytes,
        requireRipeness: false,
      );

      expect(result.source, ScanSource.edgeMl);
      expect(result.itemName, 'Banana');
      expect(fakeGemini.callCount, 0);
    });

    test('escalates to Gemini Cloud when requireRipeness is true', () async {
      fakeEdge.resultToReturn = const ProduceScanResult(
        itemName: 'Banana',
        category: 'Fruit',
        confidence: 0.99,
        source: ScanSource.edgeMl,
      );
      fakeGemini.resultToReturn = const ProduceScanResult(
        itemName: 'Cavendish Banana',
        category: 'Fruit',
        confidence: 0.98,
        source: ScanSource.geminiCloud,
        ripeness: 'Ripe',
        estDaysUntilSpoil: 4,
      );

      final result = await coordinator.scanProduce(
        dummyBytes,
        requireRipeness: true,
      );

      expect(result.source, ScanSource.geminiCloud);
      expect(result.ripeness, 'Ripe');
      expect(fakeGemini.callCount, 1);
    });

    test(
      'escalates to Gemini Cloud when Edge ML confidence is below threshold',
      () async {
        fakeEdge.resultToReturn = const ProduceScanResult(
          itemName: 'Apple',
          category: 'Fruit',
          confidence: 0.45,
          source: ScanSource.edgeMl,
          needsReview: true,
        );
        fakeGemini.resultToReturn = const ProduceScanResult(
          itemName: 'Honeycrisp Apple',
          category: 'Fruit',
          confidence: 0.92,
          source: ScanSource.geminiCloud,
        );

        final result = await coordinator.scanProduce(
          dummyBytes,
          requireRipeness: false,
        );

        expect(result.source, ScanSource.geminiCloud);
        expect(result.itemName, 'Honeycrisp Apple');
        expect(fakeGemini.callCount, 1);
      },
    );

    test('falls back gracefully to Edge ML with needsReview=true when Gemini Cloud fails', () async {
      fakeEdge.resultToReturn = const ProduceScanResult(
        itemName: 'Banana',
        category: 'Fruit',
        confidence: 0.95,
        source: ScanSource.edgeMl,
        needsReview: false,
      );
      fakeGemini.errorToThrow = Exception('500 Server Error');

      final result = await coordinator.scanProduce(
        dummyBytes,
        requireRipeness: true,
      );

      expect(result.source, ScanSource.edgeMl);
      expect(result.itemName, 'Banana');
      expect(result.needsReview, isTrue);
    });
  });
}
