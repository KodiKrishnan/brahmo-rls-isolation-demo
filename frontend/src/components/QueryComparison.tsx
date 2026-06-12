"use client";

import { useEffect, useState } from "react";

type ComparisonResult = {
  [key: string]: number;
};

export default function QueryComparison() {
  const [data, setData] = useState<ComparisonResult>({});

  useEffect(() => {
    fetch("http://localhost:8000/compare")
      .then((res) => res.json())
      .then((result) => setData(result))
      .catch(console.error);
  }, []);

  return (
    <div
      style={{
        marginTop: "30px",
        border: "1px solid #ddd",
        padding: "20px",
        borderRadius: "8px",
      }}
    >
      <h2>Query Comparison</h2>

      <table
        style={{
          width: "100%",
          borderCollapse: "collapse",
        }}
      >
        <thead>
          <tr>
            <th
              style={{
                borderBottom: "1px solid #ccc",
                textAlign: "left",
                padding: "8px",
              }}
            >
              User
            </th>

            <th
              style={{
                borderBottom: "1px solid #ccc",
                textAlign: "left",
                padding: "8px",
              }}
            >
              Visible Rows
            </th>
          </tr>
        </thead>

        <tbody>
          {Object.entries(data).map(([user, count]) => (
            <tr key={user}>
              <td
                style={{
                  padding: "8px",
                  borderBottom: "1px solid #eee",
                }}
              >
                {user}
              </td>

              <td
                style={{
                  padding: "8px",
                  borderBottom: "1px solid #eee",
                }}
              >
                {count}
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}
