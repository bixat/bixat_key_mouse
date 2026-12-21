use std::time::Duration;

use enigo::{Direction, InputResult, Key, Keyboard, Mouse};

use crate::helpers::{
    get_axis_by_index, get_coordinate_by_index, get_direction_by_index, get_mouse_button_by_index,
};
use crate::session::with_enigo;

#[flutter_rust_bridge::frb(sync)]
pub fn move_mouse_base(x: i32, y: i32, coordinate: i32) -> Result<(), String> {
    with_enigo(|enigo| enigo.move_mouse(x, y, get_coordinate_by_index(coordinate)))
}

#[flutter_rust_bridge::frb(sync)]
pub fn press_mouse_button_base(button: i32, direction: i32) -> Result<(), String> {
    with_enigo(|enigo| {
        enigo.button(
            get_mouse_button_by_index(button),
            get_direction_by_index(direction),
        )
    })
}

#[flutter_rust_bridge::frb(sync)]
pub fn enter_text_base(text: &str) -> Result<(), String> {
    with_enigo(|enigo| enigo.text(text))
}

/// `key` is the platform's own key code: a virtual-key code on Windows and
/// macOS, a keysym on Linux.
#[flutter_rust_bridge::frb(sync)]
pub fn simulate_key_base(key: u32, direction: i32) -> Result<(), String> {
    with_enigo(|enigo| enigo.key(Key::Other(key), get_direction_by_index(direction)))
}

#[flutter_rust_bridge::frb(sync)]
pub fn simulate_key_combination_base(keys: Vec<u32>, duration_ms: u64) -> Result<(), String> {
    with_enigo(|enigo| {
        let mut result: InputResult<()> = Ok(());
        let mut pressed = Vec::with_capacity(keys.len());
        for key in keys.into_iter().map(Key::Other) {
            result = enigo.key(key, Direction::Press);
            if result.is_err() {
                break;
            }
            pressed.push(key);
        }

        if result.is_ok() {
            std::thread::sleep(Duration::from_millis(duration_ms));
        }

        // Always release what was pressed, in reverse order, so that a failure
        // never leaves a modifier stuck. The first error is reported.
        for key in pressed.into_iter().rev() {
            result = result.and(enigo.key(key, Direction::Release));
        }
        result
    })
}

#[flutter_rust_bridge::frb(sync)]
pub fn scroll_mouse_base(distance: i32, axis: i32) -> Result<(), String> {
    with_enigo(|enigo| enigo.scroll(distance, get_axis_by_index(axis)))
}

#[flutter_rust_bridge::frb(init)]
pub fn init_app() {
    // Default utilities - feel free to customize
    flutter_rust_bridge::setup_default_user_utils();
}
