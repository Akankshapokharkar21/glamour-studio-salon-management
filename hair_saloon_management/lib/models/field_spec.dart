class FieldSpec {
  final String label;
  final String key;
  final String? hint;
  final bool numeric;
  final bool required;

  const FieldSpec(
    this.label,
    this.key, {
    this.hint,
    this.numeric = false,
    this.required = true,
  });
}
