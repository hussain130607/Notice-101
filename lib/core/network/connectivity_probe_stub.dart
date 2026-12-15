/// Web has no raw DNS lookup; the browser reports offline via failed requests.
Future<bool> hasInternet() async => true;
