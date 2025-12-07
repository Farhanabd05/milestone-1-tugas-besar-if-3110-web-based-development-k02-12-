import { useEffect, useState } from "react";

export default function Dashboard() {
    const [admin, setAdmin] = useState(null);
    const [loading, setLoading] = useState(true);
    const [error, setError] = useState("");

    useEffect(() => {
        const fetchDashboard = async () => {
            const token = localStorage.getItem("token");
            if (!token) {
                window.location.href = "/login";
                return;
            }

            try {
                const res = await fetch("http://localhost:3001/admin/dashboard", {
                    headers: {
                        Authorization: "Bearer " + token
                    }
                });

                if (res.status === 401) {
                    localStorage.removeItem("token");
                    window.location.href = "/login";
                    return;
                }

                const data = await res.json();
                setAdmin(data.admin);
            } catch (err) {
                console.log(err);
                setError("Failed to fetch dashboard");
            } finally {
                setLoading(false);
            }
        };

        fetchDashboard();
    }, []);

    if (loading) return null;
    if (error) return <div>{error}</div>;

    return (
        <div style={{ padding: "2rem" }}>
            <h1>Admin Dashboard</h1>
            {admin ? (
                <p>Welcome, {admin.user_id}!</p>
            ) : (
                <p>No admin data available</p>
            )}
        </div>
    );
}
