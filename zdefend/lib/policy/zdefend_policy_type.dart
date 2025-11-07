/// The possible ZDefend policy types.
enum ZDefendPolicyType {
  appSettings("App Settings"),
  phishing("Phishing"),
  privacy("Privacy"),
  threat("Threat"),
  knox("Knox");

  const ZDefendPolicyType(this.value);
  final String value;
}
