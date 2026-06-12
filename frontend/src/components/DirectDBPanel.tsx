type Props = {
  user: string;
  count: number;
};

export default function DirectDBPanel({
  user,
  count,
}: Props) {
  return (
    <div
      style={{
        marginTop: "30px",
        border: "1px solid #ddd",
        padding: "20px",
        borderRadius: "8px",
      }}
    >
      <h2>Database Enforcement</h2>

      <p>
        <strong>User:</strong> {user}
      </p>

      <p>
        <strong>Query:</strong>
      </p>

      <pre>
SELECT id, org_id, department, title
FROM knowledge_nodes;
      </pre>

      <p>
        <strong>Rows Returned:</strong> {count}
      </p>

      <p>
        Security enforcement occurs inside PostgreSQL RLS,
        not in FastAPI application code.
      </p>
    </div>
  );
}
