def:pub TextField(value: str, placeholder: str, onChange: Callable[[str], None], kind: str = "text") -> JsxElement {
    <input type={kind} value={value} placeholder={placeholder}
        onChange={lambda (e: ChangeEvent) { onChange(e.target.value); }}/>
}
