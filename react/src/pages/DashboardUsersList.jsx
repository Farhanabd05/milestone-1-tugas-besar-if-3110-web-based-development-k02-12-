import { useEffect, useState } from "react";

export default function UsersList() {
    const [users, setUsers] = useState([]);
    const [loading, setLoading] = useState(true);
    const [error, setError] = useState("");
    
    const [page, setPage] = useState(1);
    const [totalPages, setTotalPages] = useState(1);
    const limit = 10;
    
    const [search, setSearch] = useState("");
    const [roles, setRoles] = useState([]);

    const [globalFeatures, setGlobalFeatures]  = useState([]);

    const [modalOpen, setModalOpen] = useState(false);
    const [editingTarget, setEditingTarget] = useState(null); // null = global
    const [featureEdits, setFeatureEdits] = useState([]);

    const fetchUsers = async (page, search="", roles=[]) => {
        setLoading(true);
        setError("");

        const token = localStorage.getItem("token");
        if (!token) {
            window.location.href = "/login";
            return;
        }

        try {
            const roleQuery = roles.join(",");
            const res = await fetch(`http://localhost:3001/admin/users?page=${page}&limit=${limit}&search=${encodeURIComponent(search)}&roles=${roleQuery}`, {
                headers: { Authorization: "Bearer " + token }
            });

            if (!res.ok) throw new Error("Failed to fetch users");

            const data = await res.json();
            setUsers(data.users);
            setGlobalFeatures(data.globalFeatures || []);

            // Calculate total pages
            setTotalPages(Math.ceil(data.total / limit));
        } catch (err) {
            console.error(err);
            setError("Failed to fetch users");
        } finally {
            setLoading(false);
        }
    };


    // for modal and feature management
    const handleSubmitFeatureChanges = async () => {
        // validasi
        for (const f of featureEdits) {
            if (!f.is_enabled && (!f.reason || f.reason.trim() === "")) {
                alert(`Reason required for disabling: ${f.feature_name}`);
                return;
            }
        }

        const token = localStorage.getItem("token");

        const payload = {
            user_id: editingTarget, // note: null -> global
            features: featureEdits
        };

        try {
            const res = await fetch("http://localhost:3001/admin/update-features", {
                method: "POST",
                headers: {
                    "Content-Type": "application/json",
                    "Authorization": "Bearer " + token
                },
                body: JSON.stringify(payload)
            });

            if (!res.ok) throw new Error("Update failed");

            setModalOpen(false);
            fetchUsers(page, search, roles); // refresh page

        } catch (err) {
            alert("Failed to update features");
            console.error(err);
        }
    };

    // 500ms debounce for search and filter
    useEffect(()=>{
        const handler = setTimeout(() => {
            setPage(1);
            fetchUsers(1, search, roles);
        }, 500);
        return ()=> clearTimeout(handler);
    }, [search, roles]);

    useEffect(() => {
        fetchUsers(page);
    }, [page]);

    const toggleRole = (role) => {
        setRoles(prev =>
            prev.includes(role) ? prev.filter(e => e !== role) : [...prev, role]
        );
    };

    const nextPage = () => setPage(prev => Math.min(prev + 1, totalPages));
    const prevPage = () => setPage(prev => Math.max(prev - 1, 1));

    if (loading) return <p>Loading users...</p>;
    if (error) return <p>{error}</p>;

    const noUsers = users.length === 0;

    return (
        <div>
            {globalFeatures.length > 0 && (
                <div style={{ marginBottom: "1rem", padding: "1rem", background: "#f0f0f0", borderRadius: "0.5rem" }}>
                    <h4>Global Feature Flags</h4>
                    <ul>
                        {globalFeatures.map(f => (
                            <li key={f.feature_name}>
                                {f.feature_name} - {f.is_enabled ? "Enabled" : "Disabled"}
                                {f.reason ? ` (Reason: ${f.reason})` : ""}
                            </li>
                        ))}
                    </ul>
                    <button 
                        onClick={() => {
                            setEditingTarget(null); 
                            setFeatureEdits(globalFeatures.map(f => ({
                                feature_name: f.feature_name,
                                is_enabled: f.is_enabled,
                                reason: f.reason || ""
                            })));
                            setModalOpen(true);
                        }}
                    >
                        Edit Features
                    </button>
                </div>
            )}
            <div style={{ marginBottom: "1rem" }}>
                <input
                    type="text"
                    placeholder="Search name or email..."
                    value={search}
                    onChange={(e) => setSearch(e.target.value)}
                    style={{ marginRight: "1rem" }}
                />
                <label>
                    <input
                        type="checkbox"
                        checked={roles.includes("BUYER")}
                        onChange={() => toggleRole("BUYER")}
                    /> Buyer
                </label>
                <label style={{ marginLeft: "1rem" }}>
                    <input
                        type="checkbox"
                        checked={roles.includes("SELLER")}
                        onChange={() => toggleRole("SELLER")}
                    /> Seller
                </label>
            </div>

            {noUsers ? (
                <p style={{ fontStyle: "italic", color: "#888" }}>User not found</p>
            ) : (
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
                        <button
                            onClick={() => {
                                setEditingTarget(user.user_id);
                                setFeatureEdits(user.features.map(f => ({
                                    feature_name: f.name,
                                    is_enabled: f.is_enabled,
                                    reason: f.reason || ""
                                })));
                                setModalOpen(true);
                            }}
                        >
                            Edit Features
                        </button>
                    </div>
                ))}
                <div style={{ marginTop: "1rem" }}>
                    <button onClick={prevPage} disabled={page === 1}>Previous</button>
                    <span style={{ margin: "0 1rem" }}>Page {page} of {totalPages}</span>
                    <button onClick={nextPage} disabled={page === totalPages}>Next</button>
                </div>

                {modalOpen && (
                    <div style={{
                        position: "fixed",
                        inset: 0,
                        background: "rgba(0,0,0,0.4)",
                        display: "flex",
                        justifyContent: "center",
                        alignItems: "center"
                    }}>
                        <div style={{
                            background: "white",
                            padding: "1.5rem",
                            borderRadius: "0.5rem",
                            width: "400px"
                        }}>
                            <h3>{editingTarget === null ? "Edit Global Features" : "Edit User Features"}</h3>

                            <div style={{ maxHeight: "300px", overflowY: "auto" }}>
                                {featureEdits.map((f, i) => (
                                    <div key={f.feature_name} style={{ marginBottom: "1rem" }}>
                                        <label>
                                            <input 
                                                type="checkbox"
                                                checked={f.is_enabled}
                                                onChange={() => {
                                                    const updated = [...featureEdits];
                                                    updated[i].is_enabled = !updated[i].is_enabled;

                                                    // Auto-clear textbox when enabled
                                                    if (updated[i].is_enabled) updated[i].reason = "";

                                                    setFeatureEdits(updated);
                                                }}
                                            />{" "}
                                            {f.feature_name}
                                        </label>

                                        <textarea
                                            disabled={f.is_enabled}
                                            placeholder="Enter reason for disabling"
                                            value={f.reason}
                                            onChange={(e) => {
                                                const updated = [...featureEdits];
                                                
                                                // Basic sanitize (strip < >)
                                                const safeValue = e.target.value.replace(/[<>]/g, "");

                                                updated[i].reason = safeValue;
                                                setFeatureEdits(updated);
                                            }}
                                            style={{
                                                width: "100%",
                                                marginTop: "0.5rem",
                                                padding: "0.4rem"
                                            }}
                                        />
                                    </div>
                                ))}
                            </div>

                            <div style={{ marginTop: "1rem", textAlign: "right" }}>
                                <button onClick={() => setModalOpen(false)}>Cancel</button>
                                <button 
                                    style={{ marginLeft: "1rem" }}
                                    onClick={() => handleSubmitFeatureChanges()}
                                >
                                    Save
                                </button>
                            </div>
                        </div>
                    </div>
                )}
            </div>
            )};
        </div>
    );
}
