import { useEffect, useState } from "react";

export default function UsersList() {
    const [users, setUsers] = useState([]);
    const [loading, setLoading] = useState(true);
    const [error, setError] = useState("");
    const [page, setPage] = useState(1);
    const [totalPages, setTotalPages] = useState(1);
    const limit = 10;


    const fetchUsers = async (page) => {
        setLoading(true);
        setError("");

        const token = localStorage.getItem("token");
        if (!token) {
            window.location.href = "/login";
            return;
        }

        try {
            const res = await fetch(`http://localhost:3001/admin/users?page=${page}&limit=${limit}`, {
                headers: { Authorization: "Bearer " + token }
            });

            if (!res.ok) throw new Error("Failed to fetch users");

            const data = await res.json();
            setUsers(data.users);

            // Calculate total pages
            setTotalPages(Math.ceil(data.total / limit));
        } catch (err) {
            console.error(err);
            setError("Failed to fetch users");
        } finally {
            setLoading(false);
        }
    };

    useEffect(() => {
        fetchUsers(page);
    }, [page]);

    const nextPage = () => setPage(prev => Math.min(prev + 1, totalPages));
    const prevPage = () => setPage(prev => Math.max(prev - 1, 1));

    if (loading) return <p>Loading users...</p>;
    if (error) return <p>{error}</p>;

    return (
        <div style={{ display: "grid", gap: "1rem" }}>
            {users.map(user => (
                <div
                    key={user.user_id}
                    style={{
                        border: "1px solid #ccc",
                        padding: "1rem",
                        borderRadius: "0.5rem",
                        background: "#f9f9f9"
                    }}
                >
                    <h3>{user.name} ({user.role})</h3>
                    <p>Email: {user.email}</p>
                    <p>Address: {user.address || "-"}</p>
                    <p>Balance: ${user.balance}</p>
                    <p>Created At: {new Date(user.created_at).toLocaleString()}</p>
                    <p>Updated At: {new Date(user.updated_at).toLocaleString()}</p>

                    <h4>Features:</h4>
                    <ul>
                        {user.features.map(f => (
                            <li key={f.name}>
                                {f.name} - {f.is_enabled ? "Enabled" : "Disabled"} 
                                {f.reason ? ` (Reason: ${f.reason})` : ""}
                            </li>
                        ))}
                        {user.features.length === 0 && <li>No features assigned</li>}
                    </ul>
                </div>
            ))}
            <div style={{ marginTop: "1rem" }}>
                <button onClick={prevPage} disabled={page === 1}>Previous</button>
                <span style={{ margin: "0 1rem" }}>Page {page} of {totalPages}</span>
                <button onClick={nextPage} disabled={page === totalPages}>Next</button>
            </div>
        </div>
    );
}
