type Props = {
  users: string[];
  selectedUser: string;
  onChange: (user: string) => void;
};

export default function UserSelector({
  users,
  selectedUser,
  onChange,
}: Props) {
  return (
    <div>
      <label>Select User</label>

      <br />

      <select
        value={selectedUser}
        onChange={(e) => onChange(e.target.value)}
      >
        <option value="">
          Choose User
        </option>

        {users.map((user) => (
          <option
            key={user}
            value={user}
          >
            {user}
          </option>
        ))}
      </select>
    </div>
  );
}
