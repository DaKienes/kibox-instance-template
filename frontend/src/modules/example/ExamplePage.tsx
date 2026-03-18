import { useEffect, useState } from "react";
import { useTranslation } from "react-i18next";
import client from "../../core/api/client";

interface ExampleItem {
  id: number;
  name: string;
  description: string | null;
  created_at: string;
}

export default function ExamplePage() {
  const { t } = useTranslation();
  const [items, setItems] = useState<ExampleItem[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    client
      .get<ExampleItem[]>("/example")
      .then((r) => setItems(r.data))
      .catch(() => {})
      .finally(() => setLoading(false));
  }, []);

  return (
    <div className="p-6">
      <h1 className="text-xl font-bold text-text-primary mb-4">
        Example Module
      </h1>

      {loading ? (
        <p className="text-text-muted">Loading...</p>
      ) : items.length === 0 ? (
        <p className="text-text-muted">No items yet.</p>
      ) : (
        <table className="w-full text-sm">
          <thead>
            <tr className="border-b border-border text-left text-text-muted">
              <th className="py-2 px-3">ID</th>
              <th className="py-2 px-3">Name</th>
              <th className="py-2 px-3">Description</th>
            </tr>
          </thead>
          <tbody>
            {items.map((item) => (
              <tr key={item.id} className="border-b border-border">
                <td className="py-2 px-3 text-text-secondary">{item.id}</td>
                <td className="py-2 px-3 text-text-primary">{item.name}</td>
                <td className="py-2 px-3 text-text-secondary">
                  {item.description ?? "—"}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </div>
  );
}
