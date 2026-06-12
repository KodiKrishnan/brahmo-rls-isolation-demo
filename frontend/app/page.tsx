"use client";

import { useEffect, useState } from "react";
import UserSelector from "../src/components/UserSelector";
import QueryComparison from "../src/components/QueryComparison";
import RLSPolicyViewer from "../src/components/RLSPolicyViewer";
import DirectDBPanel from "../src/components/DirectDBPanel";

export default function Home() {
  const [users, setUsers] = useState<string[]>([]);
  const [selectedUser, setSelectedUser] = useState("");
  const [result, setResult] = useState<any>(null);
  const API_URL =
  process.env.NEXT_PUBLIC_API_URL || "http://localhost:8000";

  console.log("API_URL =", API_URL);

  useEffect(() => {
    fetch(`${API_URL}/users`)
      .then((res) => res.json())
      .then((data) => setUsers(data))
      .catch(console.error);
  }, []);

  useEffect(() => {
    if (!selectedUser) return;

    fetch(`${API_URL}/query/${selectedUser}`)
      .then((res) => res.json())
      .then((data) => setResult(data))
      .catch(console.error);
  }, [selectedUser]);

  return (
    <main style={{ padding: "20px" }}>
      <h1>BRAHMO RLS Isolation Demo</h1>

      <UserSelector
        users={users}
        selectedUser={selectedUser}
        onChange={setSelectedUser}
      />

      {result && (
        <>
          <div style={{ marginTop: "20px" }}>
            <h2>{result.user}</h2>
            <p>
              <strong>Visible Rows:</strong> {result.count}
            </p>
            <pre
              style={{
                background: "#f5f5f5",
                padding: "10px",
                overflowX: "auto",
              }}
            >
              {JSON.stringify(result.rows, null, 2)}
            </pre>
          </div>

          <DirectDBPanel user={result.user} count={result.count} />
        </>
      )}

      <QueryComparison />
      <RLSPolicyViewer />
    </main>
  );
}
