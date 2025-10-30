package main

import (
	"database/sql"
	"log"
	"time"

	_ "github.com/go-sql-driver/mysql"
)

var db *sql.DB
var err error

// 数据模型
type Mouse struct {
	ID        string
	FatherID  string
	MotherID  string
	BirthDate time.Time
	CageID    string
}

type Cage struct {
	ID       string
	CageName string
	MouseIDs string // 笼子中包含的小鼠 ID 列表，可以存储为字符串或 JSON 格式
}

type Breeding struct {
	FatherID   string
	MotherID   string
	MatingDate time.Time
}

func init() {
	// 设置 MySQL 数据库连接字符串
	dsn := "root:13892825885..yun@tcp(localhost:3306)/mouse?charset=utf8&parseTime=True&loc=Local"

	// 初始化数据库连接
	db, err = sql.Open("mysql", dsn)
	if err != nil {
		log.Fatal("Failed to connect to database: ", err)
	}
	// 检查数据库连接是否成功
	err = db.Ping()
	if err != nil {
		log.Fatal("Failed to ping database: ", err)
	}
}

func autoMigrate() {
	// 创建 Mouse 表
	_, err = db.Exec(`
		CREATE TABLE IF NOT EXISTS mice (
			id VARCHAR(255) PRIMARY KEY,
			father_id VARCHAR(255),
			mother_id VARCHAR(255),
			birth_date DATETIME,
			cage_id VARCHAR(255)
		);
	`)
	if err != nil {
		log.Fatal("Failed to create mice table: ", err)
	}

	// 创建 Cage 表
	_, err = db.Exec(`
		CREATE TABLE IF NOT EXISTS cages (
			id VARCHAR(255) PRIMARY KEY,
			cage_name VARCHAR(255),
			mouse_ids TEXT
		);
	`)
	if err != nil {
		log.Fatal("Failed to create cages table: ", err)
	}

	// 创建 Breeding 表
	_, err = db.Exec(`
		CREATE TABLE IF NOT EXISTS breedings (
			father_id VARCHAR(255),
			mother_id VARCHAR(255),
			mating_date DATETIME,
			PRIMARY KEY(father_id, mother_id)
		);
	`)
	if err != nil {
		log.Fatal("Failed to create breedings table: ", err)
	}
}

func main() {
	// 示例：插入一条记录
	//insertMouse := Mouse{
	//	ID:        "m001",
	//	FatherID:  "f001",
	//	MotherID:  "m001",
	//	BirthDate: time.Now(),
	//	CageID:    "c001",
	//}

	// 插入一条小鼠记录
	//_, err := db.Exec(`
	//	INSERT INTO mice (id, father_id, mother_id, birth_date, cage_id)
	//	VALUES (?, ?, ?, ?, ?)`,
	//	insertMouse.ID, insertMouse.FatherID, insertMouse.MotherID, insertMouse.BirthDate, insertMouse.CageID)
	//if err != nil {
	//	log.Fatal("Failed to insert mouse record: ", err)
	//}
	//fmt.Println("Mouse inserted successfully!")
	//
	//// 查询并打印小鼠记录
	//rows, err := db.Query("SELECT id, father_id, mother_id, birth_date, cage_id FROM mice")
	//if err != nil {
	//	log.Fatal("Failed to query mice records: ", err)
	//}
	//defer rows.Close()
	//
	//for rows.Next() {
	//	var mouse Mouse
	//	err := rows.Scan(&mouse.ID, &mouse.FatherID, &mouse.MotherID, &mouse.BirthDate, &mouse.CageID)
	//	if err != nil {
	//		log.Fatal("Failed to scan mouse record: ", err)
	//	}
	//	fmt.Printf("Mouse ID: %s, Father: %s, Mother: %s, BirthDate: %s, CageID: %s\n",
	//		mouse.ID, mouse.FatherID, mouse.MotherID, mouse.BirthDate, mouse.CageID)
	//}
}
