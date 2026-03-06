# Intentionally Vulnerable Elixir/Phoenix Application
# DO NOT USE IN PRODUCTION - FOR SECURITY TESTING ONLY

defmodule VulnerableElixirApp.Router do
  use Plug.Router
  import Plug.Conn

  # VULNERABILITY: Hardcoded secrets (CWE-798)
  @jwt_secret "super_secret_jwt_key_12345"
  @admin_password "admin123"
  @db_password "password123"
  @api_key "AKIA_FAKE_ELIXIR_KEY_FOR_TESTING_ONLY"

  # In-memory user store (simulating database)
  @users [
    %{id: 1, username: "admin", password: "hashed_password", email: "admin@example.com", role: "admin"},
    %{id: 2, username: "user", password: "hashed_password", email: "user@example.com", role: "user"}
  ]

  plug(:match)
  plug(:dispatch)

  # Home page
  get "/" do
    html = """
    <html>
    <head><title>Vulnerable Elixir App</title></head>
    <body>
      <h1>Intentionally Vulnerable Elixir/Phoenix Application</h1>
      <p>This application contains numerous security vulnerabilities for testing purposes.</p>
      <h2>Available Endpoints:</h2>
      <ul>
        <li>POST /api/login - SQL Injection</li>
        <li>GET /api/exec?cmd=ls - Command Injection</li>
        <li>GET /api/files?filename=test.txt - Path Traversal</li>
        <li>GET /api/search?query=test - XSS</li>
        <li>GET /api/proxy?url=http://example.com - SSRF</li>
        <li>POST /api/eval - Code Injection</li>
        <li>POST /api/register - Mass Assignment</li>
        <li>GET /api/users/:id - IDOR</li>
        <li>DELETE /api/admin/users/:id - Missing Authentication</li>
        <li>GET /api/debug - Sensitive Data Exposure</li>
        <li>GET /api/redirect?url=http://example.com - Open Redirect</li>
      </ul>
    </body>
    </html>
    """

    conn
    |> put_resp_content_type("text/html")
    |> send_resp(200, html)
  end

  # VULNERABILITY: SQL Injection (CWE-89)
  post "/api/login" do
    {:ok, body, conn} = read_body(conn)
    %{"username" => username, "password" => password} = Jason.decode!(body)

    # Vulnerable: String interpolation in SQL query
    query = "SELECT * FROM users WHERE username = '#{username}' AND password = '#{password}'"
    json = Jason.encode!(%{query: query, vulnerable: true})

    conn
    |> put_resp_content_type("application/json")
    |> send_resp(200, json)
  end

  # VULNERABILITY: Command Injection (CWE-78)
  get "/api/exec" do
    %{"cmd" => cmd} = fetch_query_params(conn).params

    # Vulnerable: Direct execution of user input
    {output, _} = System.cmd("sh", ["-c", cmd])

    json = Jason.encode!(%{success: true, output: output})

    conn
    |> put_resp_content_type("application/json")
    |> send_resp(200, json)
  end

  # VULNERABILITY: Path Traversal (CWE-22)
  get "/api/files" do
    %{"filename" => filename} = fetch_query_params(conn).params

    # Vulnerable: No sanitization of file path
    path = "./uploads/#{filename}"

    case File.read(path) do
      {:ok, content} ->
        json = Jason.encode!(%{content: content})

        conn
        |> put_resp_content_type("application/json")
        |> send_resp(200, json)

      {:error, reason} ->
        json = Jason.encode!(%{error: to_string(reason)})

        conn
        |> put_resp_content_type("application/json")
        |> send_resp(200, json)
    end
  end

  # VULNERABILITY: Cross-Site Scripting (XSS) (CWE-79)
  get "/api/search" do
    %{"query" => query} = fetch_query_params(conn).params

    # Vulnerable: Reflects user input without sanitization
    html = "<h1>Search Results for: #{query}</h1>"

    conn
    |> put_resp_content_type("text/html")
    |> send_resp(200, html)
  end

  # VULNERABILITY: Server-Side Request Forgery (SSRF) (CWE-918)
  get "/api/proxy" do
    %{"url" => url} = fetch_query_params(conn).params

    # Vulnerable: No URL validation
    case HTTPoison.get(url) do
      {:ok, %HTTPoison.Response{body: body}} ->
        json = Jason.encode!(%{data: String.slice(body, 0, 500)})

        conn
        |> put_resp_content_type("application/json")
        |> send_resp(200, json)

      {:error, %HTTPoison.Error{reason: reason}} ->
        json = Jason.encode!(%{error: to_string(reason)})

        conn
        |> put_resp_content_type("application/json")
        |> send_resp(200, json)
    end
  end

  # VULNERABILITY: Code Injection / Eval (CWE-94)
  post "/api/eval" do
    {:ok, body, conn} = read_body(conn)
    %{"code" => code} = Jason.decode!(body)

    # Vulnerable: Code evaluation pattern (Elixir has limited eval)
    json = Jason.encode!(%{message: "Code evaluation endpoint (vulnerable pattern)", input: code})

    conn
    |> put_resp_content_type("application/json")
    |> send_resp(200, json)
  end

  # VULNERABILITY: Mass Assignment (CWE-915)
  post "/api/register" do
    {:ok, body, conn} = read_body(conn)
    data = Jason.decode!(body)

    # Vulnerable: Allows setting 'role' field directly
    new_user = %{
      id: length(@users) + 1,
      username: data["username"],
      password: data["password"],
      email: data["email"],
      role: data["role"] || "user"  # Attacker can set role=admin
    }

    json = Jason.encode!(%{success: true, user: new_user})

    conn
    |> put_resp_content_type("application/json")
    |> send_resp(200, json)
  end

  # VULNERABILITY: Insecure Direct Object Reference (IDOR) (CWE-639)
  get "/api/users/:id" do
    user_id = String.to_integer(id)

    # Vulnerable: No authorization check
    user = Enum.find(@users, &(&1.id == user_id))

    json = Jason.encode!(%{user: user})

    conn
    |> put_resp_content_type("application/json")
    |> send_resp(200, json)
  end

  # VULNERABILITY: Missing Authentication (CWE-306)
  delete "/api/admin/users/:id" do
    user_id = String.to_integer(id)

    # Vulnerable: No authentication or authorization required
    json = Jason.encode!(%{success: true, deleted: user_id})

    conn
    |> put_resp_content_type("application/json")
    |> send_resp(200, json)
  end

  # VULNERABILITY: Sensitive Data Exposure (CWE-200)
  get "/api/debug" do
    json = Jason.encode!(%{
      jwt_secret: @jwt_secret,
      admin_password: @admin_password,
      db_password: @db_password,
      api_key: @api_key,
      users: @users
    })

    conn
    |> put_resp_content_type("application/json")
    |> send_resp(200, json)
  end

  # VULNERABILITY: Open Redirect (CWE-601)
  get "/api/redirect" do
    %{"url" => url} = fetch_query_params(conn).params

    # Vulnerable: No validation of redirect URL
    conn
    |> put_resp_header("location", url)
    |> send_resp(302, "")
  end

  # VULNERABILITY: Weak Cryptography (CWE-327)
  post "/api/hash" do
    {:ok, body, conn} = read_body(conn)
    %{"password" => password} = Jason.decode!(body)

    # Vulnerable: Using weak hash
    hash = :crypto.hash(:md5, password) |> Base.encode16(case: :lower)

    json = Jason.encode!(%{hash: hash, algorithm: "MD5"})

    conn
    |> put_resp_content_type("application/json")
    |> send_resp(200, json)
  end

  # VULNERABILITY: Insecure Randomness (CWE-330)
  get "/api/generate-token" do
    # Vulnerable: Using predictable random
    token = :rand.uniform(999_999_999) |> to_string()

    json = Jason.encode!(%{token: token, algorithm: ":rand.uniform (predictable)"})

    conn
    |> put_resp_content_type("application/json")
    |> send_resp(200, json)
  end

  # VULNERABILITY: Hardcoded Credentials (CWE-798)
  post "/api/admin-login" do
    {:ok, body, conn} = read_body(conn)
    %{"password" => password} = Jason.decode!(body)

    # Vulnerable: Hardcoded admin password
    if password == @admin_password do
      json = Jason.encode!(%{success: true, role: "admin"})

      conn
      |> put_resp_content_type("application/json")
      |> send_resp(200, json)
    else
      json = Jason.encode!(%{success: false})

      conn
      |> put_resp_content_type("application/json")
      |> send_resp(200, json)
    end
  end

  # VULNERABILITY: Information Exposure Through Error Messages (CWE-209)
  get "/api/database-connect" do
    # Vulnerable: Detailed error messages exposed
    error_msg = "Connection failed: Access denied for user 'postgres'@'localhost' using password '#{@db_password}'"

    json = Jason.encode!(%{error: error_msg, stackTrace: "Simulated stack trace"})

    conn
    |> put_resp_content_type("application/json")
    |> send_resp(200, json)
  end

  # VULNERABILITY: Missing Rate Limiting (CWE-770)
  post "/api/brute-force-target" do
    {:ok, body, conn} = read_body(conn)
    %{"password" => password} = Jason.decode!(body)

    # Vulnerable: No rate limiting, allows brute force
    if password == "correct_password" do
      json = Jason.encode!(%{success: true})

      conn
      |> put_resp_content_type("application/json")
      |> send_resp(200, json)
    else
      json = Jason.encode!(%{success: false})

      conn
      |> put_resp_content_type("application/json")
      |> send_resp(200, json)
    end
  end

  match _ do
    send_resp(conn, 404, "Not found")
  end
end
