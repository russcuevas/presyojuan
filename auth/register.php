<?php
session_start();
$host = "localhost";
$user = "root";
$pass = "";
$db   = "presyojuan";

$message = "";
$messageType = "";

if ($_SERVER["REQUEST_METHOD"] == "POST") {
    $conn = new mysqli($host, $user, $pass, $db);
    
    if ($conn->connect_error) {
        die("Connection failed: " . $conn->connect_error);
    }

    $username = $conn->real_escape_string($_POST['username']);
    $password = $_POST['password']; // In a real app, use password_hash
    $role = 'guest'; // Registration is for guests/users only

    // Check if username already exists
    $check = $conn->query("SELECT * FROM users WHERE username='$username'");
    
    if ($check->num_rows > 0) {
        $message = "❌ Username already taken!";
        $messageType = "error";
    } else {
        $sql = "INSERT INTO users (username, password, role) VALUES ('$username', '$password', '$role')";
        if ($conn->query($sql)) {
            $message = "✅ Registration successful! You can now <a href='login.php'>Login</a>";
            $messageType = "success";
        } else {
            $message = "❌ Error: " . $conn->error;
            $messageType = "error";
        }
    }
    $conn->close();
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>PresyoJuan — Register</title>
    <link rel="stylesheet" href="../style.css">
    <style>
        .register-container {
            max-width: 400px;
            margin: 100px auto;
            padding: 2rem;
        }
        .form-group { margin-bottom: 1rem; }
        .form-group label { display: block; margin-bottom: 0.5rem; color: var(--text-secondary); }
        .form-group input { width: 100%; padding: 0.8rem; background: var(--bg-card); border: 1px solid var(--border); color: var(--text-main); border-radius: 8px; }
        .msg { padding: 1rem; border-radius: 8px; margin-bottom: 1.5rem; text-align: center; font-weight: 500; }
        .msg.success { background: rgba(22, 163, 74, 0.1); color: #16a34a; border: 1px solid #16a34a; }
        .msg.error { background: rgba(226, 75, 74, 0.1); color: var(--accent); border: 1px solid var(--accent); }
    </style>
</head>
<body>
    <div class="card register-container">
        <div class="card-header" style="text-align:center; display:flex; flex-direction:column; align-items:center;">
            <img src="../presyojuan_logo_v8.svg" alt="PresyoJuan Logo" style="height:80px; margin-bottom:0.5rem;">
            <h1 class="gradient-text" style="font-size:1.6rem; margin:0;">Create Account</h1>
            <p style="color:var(--text-muted); font-size:0.9rem">Join PresyoJuan to track your budget</p>
        </div>
        
        <?php if ($message): ?>
            <div class="msg <?php echo $messageType; ?>"><?php echo $message; ?></div>
        <?php endif; ?>

        <form method="POST">
            <div class="form-group">
                <label>Username</label>
                <input type="text" name="username" required placeholder="Choose a username">
            </div>
            <div class="form-group">
                <label>Password</label>
                <input type="password" name="password" required placeholder="Min. 8 characters">
            </div>
            <button type="submit" class="btn btn-primary" style="width:100%; margin-top:1rem; display:flex; justify-content:center; align-items:center;">Register</button>
        </form>
        
        <p style="text-align:center; margin-top:1.5rem; color:var(--text-secondary); font-size:0.9rem;">
            Already have an account? <a href="login.php" style="color:var(--accent)">Login here</a>
        </p>
    </div>
</body>
</html>
