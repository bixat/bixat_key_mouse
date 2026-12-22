use std::sync::{Mutex, PoisonError};

use enigo::{Enigo, InputError, InputResult, Settings};

/// Enigo releases every held key when it is dropped, so a single instance is
/// shared by all calls. Otherwise a key could never be held between calls.
static SESSION: Mutex<Option<Enigo>> = Mutex::new(None);

/// Runs `action` with the shared Enigo instance, connecting on first use. A
/// failed connection (e.g. a missing permission) is retried on the next call.
pub fn with_enigo(action: impl FnOnce(&mut Enigo) -> InputResult<()>) -> Result<(), String> {
    let mut session = SESSION.lock().unwrap_or_else(PoisonError::into_inner);
    if session.is_none() {
        *session = Some(Enigo::new(&Settings::default()).map_err(|e| e.to_string())?);
    }
    let enigo = session.as_mut().expect("the session was just connected");

    let result = action(enigo);
    if matches!(result, Err(InputError::Simulate(_))) {
        // The connection may be broken: reconnect on the next call.
        *session = None;
    }
    result.map_err(|e| e.to_string())
}
