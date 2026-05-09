import 'package:flutter/material.dart';
import 'package:momi/core/constants/model_constants.dart';

class ModelSelectorSheet extends StatelessWidget {
  const ModelSelectorSheet({
    super.key,
    required this.currentModel,
    required this.onSelected,
  });

  final MimoModelId currentModel;
  final ValueChanged<MimoModelId> onSelected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '选择模型',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          ...MimoModelId.values.where((m) => !m.isTts).map((model) {
            return ListTile(
              leading: Icon(
                model == currentModel ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                color: model == currentModel ? Theme.of(context).colorScheme.primary : null,
              ),
              title: Text(model.displayName),
              subtitle: Text('最大 ${model.defaultMaxTokens} tokens'),
              onTap: () {
                onSelected(model);
                Navigator.pop(context);
              },
            );
          }),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
