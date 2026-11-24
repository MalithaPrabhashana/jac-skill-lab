import { ChangeEvent } from "react";

interface Props {
  value: string;
  placeholder: string;
  onChange: (value: string) => void;
  type?: "text" | "password";
}

export default function TextField({ value, placeholder, onChange, type = "text" }: Props) {
  return (
    <input
      type={type}
      value={value}
      placeholder={placeholder}
      onChange={(e: ChangeEvent<HTMLInputElement>) => onChange(e.target.value)}
    />
  );
}
