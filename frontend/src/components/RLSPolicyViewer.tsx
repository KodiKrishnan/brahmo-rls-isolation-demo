export default function RLSPolicyViewer() {
  const policies = [
    {
      title: "Organization Isolation",
      description:
        "Users can only access records belonging to their organization.",
    },
    {
      title: "Department Scope",
      description:
        "Users can only access records from their department, hospital-wide records, or zone-2 records.",
    },
    {
      title: "Permission Ceiling",
      description:
        "Users can only access records at or above their hierarchy threshold unless they are HOD or ADMIN.",
    },
    {
      title: "Compliance Filter",
      description:
        "MNPI and CONFIDENTIAL records require matching clearance tags.",
    },
  ];

  return (
    <div
      style={{
        marginTop: "30px",
        border: "1px solid #ddd",
        padding: "20px",
        borderRadius: "8px",
      }}
    >
      <h2>RLS Security Boundaries</h2>

      {policies.map((policy, index) => (
        <div
          key={index}
          style={{
            marginTop: "15px",
            padding: "10px",
            border: "1px solid #eee",
            borderRadius: "5px",
          }}
        >
          <strong>{policy.title}</strong>

          <p>{policy.description}</p>
        </div>
      ))}
    </div>
  );
}
