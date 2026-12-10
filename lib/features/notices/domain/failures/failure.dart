/// Why a load or save failed, in words the app can act on.
///
/// The repository turns every Dio or parsing error into one of these, so no raw exception text
/// ever reaches the screen. The screen shows a translated message per value (e.g.
/// `errors.network`).
enum Failure implements Exception {
  /// No connection, or the request timed out.
  network,

  /// The server answered with an error (4xx / 5xx).
  server,

  /// Anything else, such as a response we could not read.
  unknown,
}
