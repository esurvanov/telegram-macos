import CRT
@discardableResult func setenv(_ name: String, _ value: String, _ overwrite: Int32) -> Int32 { _putenv_s(name, value) }
