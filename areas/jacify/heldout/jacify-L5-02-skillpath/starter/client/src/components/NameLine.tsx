// "Label: a, b, c", or "Label: none" for an empty list.
export default function NameLine({ label, names }: { label: string; names: string[] }) {
  return <p>{`${label}: ${names.length ? names.join(", ") : "none"}`}</p>;
}
