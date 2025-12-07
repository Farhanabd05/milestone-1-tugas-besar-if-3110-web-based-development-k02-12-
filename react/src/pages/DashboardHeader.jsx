export default function Header({ admin }) {
    if (!admin) return null; // nothing renders until admin info exists

    return (
        <header style={{ padding: "1rem", background: "#eee", marginBottom: "2rem" }}>
            <h2>Welcome, {admin.name}!</h2>
            <p>Email: {admin.email} | Role: {admin.role}</p>
        </header>
    );
}