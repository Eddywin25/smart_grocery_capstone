# Integration preparation: 20-class model into the team recognition pipeline

This note is a handoff checklist for integrating the separately trained produce classifier into the team's existing recognition flow. It does not add a second scanner, recognition coordinator, camera pipeline, or cloud service.

## Existing team integration point

PR #29 supplies the app-level recognition architecture:

- `EdgeMlService` loads and runs the local TensorFlow Lite model.
- `RecognitionCoordinator.scanProduce(...)` decides whether to accept the local prediction or escalate to Gemini.
- `ProduceScanResult` is the shared result type consumed by the app.
- The barcode scanner remains a separate path for packaged goods.

The intended integration is to adapt the local `EdgeMlService` implementation to the 20-class model while preserving the coordinator and result contract.

## What must change when the final model is supplied

1. **Labels** — load the 20 labels in `assets/ml/grocery_labels.json` in numeric output-index order. The order is part of the model contract; do not alphabetize it or map through the 1,001-class ImageNet list.
2. **Tensor validation** — inspect the exported file before choosing the inference path. Verify input shape, output shape, tensor types, and quantization parameters. Expected training contract is input `[1, 224, 224, 3]`, output `[1, 20]`, RGB float32 with MobileNetV2 preprocessing.
3. **Preprocessing parity** — PR #29 currently has a preprocessing helper that center-crops to a square and can prepare either uint8 or normalized float input. The training pipeline described for this model resizes images to 224 × 224 and applies MobileNetV2 preprocessing. Confirm the notebook's exact resize/crop behavior and match it exactly; do not assume center-cropping is equivalent.
4. **Output interpretation** — return the winning label and its model score through the existing `ProduceScanResult` type. Preserve the team's `RecognitionCoordinator` confidence-routing and Gemini fallback behavior unless the team explicitly changes its agreed threshold.
5. **User confirmation** — predictions remain suggestions for a single produce item. Keep the existing review/confirmation experience; do not turn the classifier into an object detector or claim it counts multiple items.

## Checks to run with the final artifact

- Label file has exactly 20 unique, non-empty labels and matches output indices 0–19.
- Input and output tensor shapes and types match the implemented preprocessing and output buffer.
- A known sample image produces a finite 20-value output; the winning index maps to the expected label.
- A local high-confidence prediction returns without a Gemini request.
- A low-confidence prediction escalates through the existing coordinator.
- If Gemini is unavailable, the existing local-result review fallback still works.
- Run Flutter analysis and tests, then test inference on a physical Android device.
- Record model file size, accuracy, and end-to-end scan response time for the project report.

## Final model supplied — remaining validation

The final model files have now been supplied. The evaluation reports 83.22% accuracy, 0.7717 macro F1, and 0.8316 weighted F1 across 1,341 test images. The TFLite artifact is 8,988,336 bytes (8.57 MiB); the Keras source artifact is 9,922,425 bytes (9.46 MiB). The Keras configuration confirms a 224 × 224 × 3 input, MobileNetV2 feature extractor, and 20-unit softmax output.

The weaker classes are Red-Grapefruit (F1 0.357), Plum (0.457), Mango (0.452), Lemon (0.556), Lime (0.561), and Orange (0.537). Orange/Red-Grapefruit and Lime/Mango confusions are visible in the supplied confusion matrix. Preserve confidence-based review and Gemini fallback; do not adjust the coordinator threshold solely from aggregate metrics.

Still required before code integration: inspect the TFLite runtime tensors using a TFLite interpreter, confirm exact preprocessing against the final notebook, add the actual TFLite binary to the repository, and run interpreter/inference checks. On-device latency, memory/battery impact, and Android behavior remain unmeasured. The Keras file is not intended to be packaged in the mobile app.


## Findings from inspecting the current team PRs

The following details were verified against PR #29's current head and PR #42's current head on November 28, 2026. Both PRs are still open and target `main`; their branches may change before merge.

### Specific changes needed inside `EdgeMlService`

- Replace the current 1,001-line ImageNet `labels.txt` contract with the exact 20-label JSON order in this branch. The current service's static `_canonicalProduceMap` is built around ImageNet and a different 25-item backend list. A 20-class model should use its own output-index labels directly; it must not pass through the ImageNet whitelist.
- Validate that there is one input tensor with shape `[1, 224, 224, 3]`, one output tensor with shape `[1, 20]`, and exactly 20 labels before accepting inference results. Fail clearly if the exported model differs, rather than silently guessing.
- The existing float-input path computes `(channel - 127.5) / 127.5`, which is consistent with MobileNetV2's usual `preprocess_input` scaling to [-1, 1]. Keep it only if the final model is exported with float32 input and the notebook confirms the same RGB channel order and image geometry.
- The current quantized-input path sends raw RGB bytes for uint8 input. That is only correct for a model whose input quantization parameters make raw pixel values the expected representation. For a genuinely quantized tensor, inspect its scale and zero-point and quantize using those values.
- The current quantized-output path divides uint8 outputs by 255. That is not generally valid for arbitrary TFLite quantization. Use the output tensor's scale and zero-point to dequantize, or use the float output directly when the model is float32.
- The current helper center-crops to a square. The final preprocessing must match the training/validation pipeline exactly. If training stretches images to 224 × 224, use that; if training center-crops or aspect-preserving resizes, reproduce that exact behavior instead.
- The current service invents fallback alternatives such as Banana/Apple when it has no runner-up labels. Do not fabricate alternatives for the 20-class model; return the actual next-highest model labels, or an empty list if none are valid.
- The current `_inferCategory` uses a hand-written fruit/vegetable keyword list. Confirm the app's expected category values before changing it; class names and inventory categories are separate concepts.

### Existing UI handoff

PR #42 adds the add-item navigation and an `FoodRecognitionScreen`, but that screen is currently a placeholder. Once the team merges/reconciles the PRs, the intended UI connection is for that existing screen/flow to call PR #29's `RecognitionCoordinator.scanProduce(...)` and consume its `ProduceScanResult`. Do not create a second recognition screen or a second coordinator. Preserve the manual-entry route as the fallback when recognition cannot produce a usable result.

### Coordinator behavior to preserve

PR #29's coordinator already:
- returns a confident local result without calling Gemini when ripeness analysis is not requested;
- sends low-confidence local predictions to Gemini;
- sends ripeness requests to Gemini; and
- returns the local prediction marked for review if Gemini fails but local inference succeeded.

The model adapter should supply a trustworthy score and label so these existing decisions remain meaningful. The coordinator's default threshold is 0.75 in the inspected code. The PR description mentions a 10-second timeout, but the coordinator method itself does not visibly wrap the Gemini call in a timeout; verify where that timeout is implemented before relying on it.

### Integration sequence after PRs are reconciled

1. Re-check the merged `main` versions of the service, coordinator, result model, and add-item screen; do not blindly patch the current PR heads.
2. Add the final model asset and replace only the local model/label/preprocessing/output adapter.
3. Connect the existing produce-recognition UI to the coordinator's existing entry point.
4. Add focused tests for label-index mapping, tensor contract validation, preprocessing parity, high/low-confidence routing, and Gemini-offline fallback.
5. Run Flutter analysis/tests and validate on Android hardware.
