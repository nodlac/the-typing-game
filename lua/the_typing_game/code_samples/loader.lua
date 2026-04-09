local Loader = {}

Loader.samples_dir = vim.fn.stdpath("data") .. "/the-typing-game/samples"

function Loader.init()
  vim.fn.mkdir(Loader.samples_dir, "p")
end

function Loader.get_sample(language)
  Loader.init()

  local path = Loader.samples_dir .. "/" .. language .. ".txt"

  local file = io.open(path, "r")
  if not file then
    return Loader.get_fallback_sample(language)
  end

  local lines = {}
  for line in file:lines() do
    table.insert(lines, line)
  end
  file:close()

  if #lines == 0 then
    return Loader.get_fallback_sample(language)
  end

  return lines
end

function Loader.get_fallback_sample(language)
  local samples = {
    typescript = {
      "export interface User {",
      "  id: number;",
      "  name: string;",
      "  email: string;",
      "  createdAt: Date;",
      "}",
      "",
      "export class UserService {",
      "  private users: Map<number, User> = new Map();",
      "",
      "  constructor() {",
      "    this.loadUsers();",
      "  }",
      "",
      "  private loadUsers(): void {",
      "    const stored = localStorage.getItem('users');",
      "    if (stored) {",
      "      const data = JSON.parse(stored);",
      "      data.forEach((u: User) => this.users.set(u.id, u));",
      "    }",
      "  }",
      "",
      "  getUser(id: number): User | undefined {",
      "    return this.users.get(id);",
      "  }",
      "",
      "  async createUser(data: Partial<User>): Promise<User> {",
      "    const id = Date.now();",
      "    const user: User = {",
      "      id,",
      "      name: data.name || '',",
      "      email: data.email || '',",
      "      createdAt: new Date(),",
      "    };",
      "    this.users.set(id, user);",
      "    await this.save();",
      "    return user;",
      "  }",
      "",
      "  private async save(): Promise<void> {",
      "    const data = Array.from(this.users.values());",
      "    localStorage.setItem('users', JSON.stringify(data));",
      "  }",
      "}",
    },
    python = {
      "from dataclasses import dataclass",
      "from typing import Optional, List",
      "import json",
      "",
      "@dataclass",
      "class User:",
      "    id: int",
      "    name: str",
      "    email: str",
      "    created_at: str",
      "",
      "class UserService:",
      "    def __init__(self, storage_path: str = 'users.json'):",
      "        self.storage_path = storage_path",
      "        self.users: dict[int, User] = {}",
      "        self.load_users()",
      "",
      "    def load_users(self) -> None:",
      "        try:",
      "            with open(self.storage_path, 'r') as f:",
      "                data = json.load(f)",
      "                self.users = {u['id']: User(**u) for u in data}",
      "        except FileNotFoundError:",
      "            self.users = {}",
      "",
      "    def get_user(self, user_id: int) -> Optional[User]:",
      "        return self.users.get(user_id)",
      "",
      "    def create_user(self, name: str, email: str) -> User:",
      "        user_id = int(datetime.now().timestamp())",
      "        user = User(",
      "            id=user_id,",
      "            name=name,",
      "            email=email,",
      "            created_at=datetime.now().isoformat()",
      "        )",
      "        self.users[user_id] = user",
      "        self.save_users()",
      "        return user",
      "",
      "    def save_users(self) -> None:",
      "        with open(self.storage_path, 'w') as f:",
      "            data = [u.__dict__ for u in self.users.values()]",
      "            json.dump(data, f, indent=2)",
    },
    go = {
      "package main",
      "",
      "import (",
      '    "encoding/json"',
      '    "fmt"',
      '    "os"',
      ")",
      "",
      "type User struct {",
      "    ID        int    `json:\"id\"`",
      "    Name      string `json:\"name\"`",
      "    Email     string `json:\"email\"`",
      "    CreatedAt string `json:\"created_at\"`",
      "}",
      "",
      "type UserService struct {",
      "    users map[int]User",
      "}",
      "",
      "func NewUserService() *UserService {",
      "    return &UserService{",
      "        users: make(map[int]User),",
      "    }",
      "}",
      "",
      "func (s *UserService) Load(path string) error {",
      "    data, err := os.ReadFile(path)",
      "    if err != nil {",
      "        return err",
      "    }",
      "    return json.Unmarshal(data, &s.users)",
      "}",
      "",
      "func (s *UserService) GetUser(id int) (User, bool) {",
      "    u, ok := s.users[id]",
      "    return u, ok",
      "}",
      "",
      "func (s *UserService) CreateUser(name, email string) User {",
      "    id := len(s.users) + 1",
      "    user := User{",
      "        ID:        id,",
      "        Name:      name,",
      "        Email:     email,",
      "        CreatedAt: fmt.Sprintf(\"%d\", id),",
      "    }",
      "    s.users[id] = user",
      "    return user",
      "}",
    },
  }

  if samples[language] then
    return samples[language]
  end

  return {
    "// Sample code for " .. language,
    "// Add your code samples to data/samples/" .. language .. "/",
    "// or configure custom_samples in setup()",
    "func main() {",
    "    println(\"Hello, World!\")",
    "}",
  }
end

function Loader.get_logical_start(lines)
  local start_positions = {}

  for i, line in ipairs(lines) do
    if line:match("^func ") or
       line:match("^function ") or
       line:match("^class ") or
       line:match("^export ") or
       line:match("^import ") or
       line:match("^#include") or
       line:match("^package ") or
       line:match("^pub fn") or
       line:match("^def ") or
       line:match("^async ") or
       line:match("^const ") or
       line:match("^let ") or
       line:match("^var ") then
      table.insert(start_positions, i)
    end
  end

  if #start_positions == 0 then
    return math.random(1, math.max(1, #lines - 50))
  end

  return start_positions[math.random(1, #start_positions)]
end

function Loader.load_from_github(owner_repo, path)
  local url = string.format("https://raw.githubusercontent.com/%s/main/%s", owner_repo, path)

  local handle = io.popen(string.format("curl -sL %q 2>/dev/null", url))
  if not handle then
    return nil
  end

  local content = handle:read("*all")
  handle:close()

  if content == "" or content:match("404") then
    return nil
  end

  local lines = {}
  for line in content:gmatch("[^\r\n]+") do
    table.insert(lines, line)
  end

  return lines
end

function Loader.load_from_local(path)
  local expanded = vim.fn.expand(path)

  local file = io.open(expanded, "r")
  if not file then
    return nil
  end

  local lines = {}
  for line in file:lines() do
    table.insert(lines, line)
  end
  file:close()

  return lines
end

function Loader.get_gauntlet_sample(language)
  local gauntlet = {
    go = {
      "package main",
      "",
      "import (",
      '\t"encoding/json"',
      '\t"fmt"',
      '\t"net/http"',
      ")",
      "",
      "type Response struct {",
      "\tMessage string `json:\"message\"`",
      "\tStatus  int    `json:\"status\"`",
      "}",
      "",
      "func handler(w http.ResponseWriter, r *http.Request) {",
      "\tw.Header().Set(\"Content-Type\", \"application/json\")",
      "\tresp := Response{Message: \"Hello, World!\", Status: 200}",
      "\tjson.NewEncoder(w).Encode(resp)",
      "}",
      "",
      "func main() {",
      "\thttp.HandleFunc(\"/\", handler)",
      '\tfmt.Println("Server starting on :8080")',
      "\thttp.ListenAndServe(\":8080\", nil)",
      "}",
    },
    python = {
      "from flask import Flask, jsonify",
      "import os",
      "",
      "app = Flask(__name__)",
      "",
      "",
      "@app.route('/')",
      "def index():",
      '    return jsonify({"message": "Hello, World!", "status": 200})',
      "",
      "",
      "@app.route('/health')",
      "def health():",
      '    return jsonify({"status": "healthy"})',
      "",
      "",
      "if __name__ == '__main__':",
      "    port = int(os.environ.get('PORT', 8080))",
      "    app.run(host='0.0.0.0', port=port)",
    },
    typescript = {
      "import express, { Request, Response } from 'express';",
      "",
      "const app = express();",
      "const PORT = process.env.PORT || 8080;",
      "",
      "app.use(express.json());",
      "",
      "app.get('/', (req: Request, res: Response) => {",
      "  res.json({ message: 'Hello, World!', status: 200 });",
      "});",
      "",
      "app.get('/health', (req: Request, res: Response) => {",
      "  res.json({ status: 'healthy' });",
      "});",
      "",
      "app.listen(PORT, () => {",
      "  console.log(`Server running on port ${PORT}`);",
      "});",
    },
    cpp = {
      "#include <iostream>",
      "#include <nlohmann/json.hpp>",
      "#include <string>",
      "#include <map>",
      "",
      "using json = nlohmann::json;",
      "",
      "class Router {",
      "private:",
      "    std::map<std::string, std::string> routes;",
      "public:",
      "    void addRoute(const std::string& path, const std::string& handler) {",
      "        routes[path] = handler;",
      "    }",
      "",
      "    std::string handleRequest(const std::string& path) {",
      "        if (routes.count(path)) {",
      "            return routes[path];",
      "        }",
      "        return \"{\\\"error\\\": \\\"Not Found\\\"}\";",
      "    }",
      "};",
      "",
      "int main() {",
      "    Router router;",
      "    router.addRoute(\"/\", \"{\\\"message\\\": \\\"Hello, World!\\\", \\\"status\\\": 200}\");",
      "    router.addRoute(\"/health\", \"{\\\"status\\\": \\\"healthy\\\"}\");",
      "",
      "    std::cout << \"Server running on port 8080\" << std::endl;",
      "    return 0;",
      "}",
    },
    ruby = {
      "require 'sinatra'",
      "require 'json'",
      "",
      "set :port, 8080",
      "set :bind, '0.0.0.0'",
      "",
      "get '/' do",
      "  content_type :json",
      '  { message: "Hello, World!", status: 200 }.to_json',
      "end",
      "",
      "get '/health' do",
      "  content_type :json",
      '  { status: "healthy" }.to_json',
      "end",
      "",
      "get '/users/:id' do",
      "  content_type :json",
      "  { id: params[:id], name: 'User ' + params[:id] }.to_json",
      "end",
    },
    html = {
      "<!DOCTYPE html>",
      "<html lang=\"en\">",
      "<head>",
      "  <meta charset=\"UTF-8\">",
      "  <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">",
      "  <title>API Documentation</title>",
      "</head>",
      "<body>",
      "  <h1>API Endpoints</h1>",
      "  <div class=\"endpoint\">",
      "    <span class=\"method\">GET</span> /",
      "    <p>Returns: { \"message\": \"Hello, World!\", \"status\": 200 }</p>",
      "  </div>",
      "  <div class=\"endpoint\">",
      "    <span class=\"method\">GET</span> /health",
      "    <p>Returns: { \"status\": \"healthy\" }</p>",
      "  </div>",
      "</body>",
      "</html>",
    },
    css = {
      ":root {",
      "  --primary-color: #3498db;",
      "  --success-color: #2ecc71;",
      "  --bg-color: #f5f5f5;",
      "}",
      "",
      "* {",
      "  box-sizing: border-box;",
      "  margin: 0;",
      "  padding: 0;",
      "}",
      "",
      "body {",
      "  font-family: system-ui, sans-serif;",
      "  background-color: var(--bg-color);",
      "}",
      "",
      ".container {",
      "  max-width: 1200px;",
      "  margin: 0 auto;",
      "  padding: 2rem;",
      "}",
      "",
      ".btn {",
      "  padding: 0.75rem 1.5rem;",
      "  background: var(--primary-color);",
      "  color: white;",
      "  border: none;",
      "  border-radius: 8px;",
      "  cursor: pointer;",
      "}",
    },
    kotlin = {
      "package com.example",
      "",
      "import io.ktor.server.engine.*",
      "import io.ktor.server.netty.*",
      "import io.ktor.application.*",
      "import io.ktor.response.*",
      "import io.ktor.routing.*",
      "import io.ktor.http.*",
      "",
      "data class Response(val message: String, val status: Int)",
      "data class HealthResponse(val status: String)",
      "",
      "fun main() {",
      "    embeddedServer(Netty, port = 8080) {",
      "        routing {",
      "            get(\"/\") {",
      "                call.respondText(\"{\\\"message\\\": \\\"Hello, World!\\\", \\\"status\\\": 200}\", ContentType.Application.Json)",
      "            }",
      "            get(\"/health\") {",
      "                call.respondText(\"{\\\"status\\\": \\\"healthy\\\"}\", ContentType.Application.Json)",
      "            }",
      "        }",
      "    }.start(wait = true)",
      "}",
    },
    swift = {
      "import Vapor",
      "",
      "struct MessageResponse: Content {",
      "    let message: String",
      "    let status: Int",
      "}",
      "",
      "struct HealthResponse: Content {",
      "    let status: String",
      "}",
      "",
      "func routes(_ app: Application) throws {",
      "    get { req async throws in",
      "        return MessageResponse(message: \"Hello, World!\", status: 200)",
      "    }",
      "    get(\"health\") { req async throws in",
      "        return HealthResponse(status: \"healthy\")",
      "    }",
      "    get(\"users\", \":id\") { req async throws in",
      "        let userId = try req.parameters.require(String.self)",
      "        return MessageResponse(message: \"User \\(userId)\", status: 200)",
      "    }",
      "}",
      "",
      "try app.run()",
    },
    java = {
      "package com.example;",
      "",
      "import com.sun.net.httpserver.*;",
      "import java.io.*;",
      "import java.net.*;",
      "",
      "public class Server {",
      "    public static void main(String[] args) throws IOException {",
      "        HttpServer server = HttpServer.create(new InetSocketAddress(8080), 0);",
      "        server.createContext(\"/\", exchange -> {",
      "            String response = \"{\\\"message\\\": \\\"Hello, World!\\\", \\\"status\\\": 200}\";",
      "            exchange.getResponseHeaders().set(\"Content-Type\", \"application/json\");",
      "            exchange.sendResponseHeaders(200, response.length());",
      "            exchange.getResponseBody().write(response.getBytes());",
      "        });",
      "        server.createContext(\"/health\", exchange -> {",
      "            String response = \"{\\\"status\\\": \\\"healthy\\\"}\";",
      "            exchange.getResponseHeaders().set(\"Content-Type\", \"application/json\");",
      "            exchange.sendResponseHeaders(200, response.length());",
      "            exchange.getResponseBody().write(response.getBytes());",
      "        });",
      "        server.start();",
      "        System.out.println(\"Server started on port 8080\");",
      "    }",
      "}",
    },
    elixir = {
      "defmodule MyApp.Router do",
      "  use Plug.Router",
      "",
      "  plug :match",
      "  plug :dispatch",
      "",
      "  get \"/\" do",
      "    conn",
      "    |> put_resp_content_type(\"application/json\")",
      "    |> send_resp(200, Jason.encode!(%{message: \"Hello, World!\", status: 200}))",
      "  end",
      "",
      "  get \"/health\" do",
      "    conn",
      "    |> put_resp_content_type(\"application/json\")",
      "    |> send_resp(200, Jason.encode!(%{status: \"healthy\"}))",
      "  end",
      "",
      "  get \"/users/:id\" do",
      "    conn",
      "    |> put_resp_content_type(\"application/json\")",
      "    |> send_resp(200, Jason.encode!(%{id: id, name: \"User #{id}\"}))",
      "  end",
      "",
      "  match _ do",
      "    send_resp(conn, 404, \"Not Found\")",
      "  end",
      "end",
    },
    ocaml = {
      "(* HTTP Server in OCaml *)",
      "",
      "type response = {",
      "  message : string;",
      "  status : int;",
      "}",
      "",
      "let json_of_response r =",
      "  Printf.sprintf \"{\\\"message\\\": \\\"%s\\\", \\\"status\\\": %d}\" r.message r.status",
      "",
      "let () =",
      "  let port = 8080 in",
      "  print_endline (Printf.sprintf \"Server running on port %d\" port)",
    },
    haskell = {
      "{-# LANGUAGE OverloadedStrings #-}",
      "",
      "module Main where",
      "",
      "import Web.Scotty",
      "import Data.Aeson (object, (.=))",
      "",
      "main :: IO ()",
      "main = do",
      "    putStrLn \"Starting server on port 8080\"",
      "    scotty 8080 $ do",
      "        get \"/\" $ do",
      "            json $ object [",
      "                \"message\" .= (\"Hello, World!\" :: String),",
      "                \"status\" .= (200 :: Int)",
      "            ]",
      "        get \"/health\" $ do",
      "            json $ object [",
      "                \"status\" .= (\"healthy\" :: String)",
      "            ]",
    },
    sql = {
      "-- Database Schema",
      "CREATE TABLE IF NOT EXISTS users (",
      "    id SERIAL PRIMARY KEY,",
      "    name VARCHAR(255) NOT NULL,",
      "    email VARCHAR(255) UNIQUE NOT NULL,",
      "    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP",
      ");",
      "",
      "INSERT INTO users (name, email) VALUES",
      "    ('Alice', 'alice@example.com'),",
      "    ('Bob', 'bob@example.com'),",
      "    ('Charlie', 'charlie@example.com');",
      "",
      "-- Stored Procedure",
      "CREATE OR REPLACE FUNCTION get_user(p_id INTEGER)",
      "RETURNS JSON AS $$",
      "DECLARE",
      "    result JSON;",
      "BEGIN",
      "    SELECT json_build_object(",
      "        'id', id,",
      "        'name', name,",
      "        'email', email,",
      "        'status', 200",
      "    ) INTO result",
      "    FROM users WHERE id = p_id;",
      "    RETURN COALESCE(result, json_build_object('error', 'Not found', 'status', 404));",
      "END;",
      "$$ LANGUAGE plpgsql;",
    },
  }

  return gauntlet[language] or nil
end

return Loader
