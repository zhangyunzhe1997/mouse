-- ============================================================
-- 1️⃣ 小鼠个体表（核心）
-- ============================================================
CREATE TABLE mice (
                      id              BIGINT AUTO_INCREMENT PRIMARY KEY,
                      mouse_id        VARCHAR(32) NOT NULL UNIQUE COMMENT '小鼠唯一编号（业务ID，如 M202510001）',
                      sex             ENUM('M', 'F') NOT NULL COMMENT '性别：M=雄，F=雌',
                      strain          VARCHAR(64) DEFAULT NULL COMMENT '品系，如 C57BL/6',
                      color           VARCHAR(32) DEFAULT NULL COMMENT '毛色',
                      weight          DECIMAL(5,2) DEFAULT NULL COMMENT '体重（g）',
                      birth_date      DATE DEFAULT NULL COMMENT '出生日期',
                      father_id       VARCHAR(32) DEFAULT NULL COMMENT '父鼠ID（关联 mice.mouse_id）',
                      mother_id       VARCHAR(32) DEFAULT NULL COMMENT '母鼠ID（关联 mice.mouse_id）',
                      mating_date     DATE DEFAULT NULL COMMENT '父母交配日期',
                      cage_id         VARCHAR(32) DEFAULT NULL COMMENT '当前所在笼子ID（关联 cages.cage_id）',
                      group_tag       VARCHAR(64) DEFAULT NULL COMMENT '实验分组标签',
                      notes           TEXT DEFAULT NULL COMMENT '备注',
                      created_at      DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                      updated_at      DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',

                      INDEX idx_father (father_id),
                      INDEX idx_mother (mother_id),
                      INDEX idx_cage (cage_id),
                      CONSTRAINT fk_mice_father FOREIGN KEY (father_id) REFERENCES mice(mouse_id) ON DELETE SET NULL ON UPDATE CASCADE,
                      CONSTRAINT fk_mice_mother FOREIGN KEY (mother_id) REFERENCES mice(mouse_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='小鼠个体信息表';


-- ============================================================
-- 2️⃣ 笼子信息表
-- ============================================================
CREATE TABLE cages (
                       id              BIGINT AUTO_INCREMENT PRIMARY KEY,
                       cage_id         VARCHAR(32) NOT NULL UNIQUE COMMENT '笼子编号（业务ID，如 C20251001）',
                       location        VARCHAR(128) DEFAULT NULL COMMENT '位置描述，如 饲养房3-货架2-层1',
                       caretaker_id    BIGINT DEFAULT NULL COMMENT '负责饲养员ID（关联 users.id）',
                       notes           TEXT DEFAULT NULL COMMENT '备注（清洁周期、注意事项等）',
                       created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
                       updated_at      DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

                       INDEX idx_caretaker (caretaker_id),
                       CONSTRAINT fk_cages_caretaker FOREIGN KEY (caretaker_id) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='笼子信息表';


-- ============================================================
-- 3️⃣ 交配记录表（谱系历史）
-- ============================================================
CREATE TABLE breeding_records (
                                  id              BIGINT AUTO_INCREMENT PRIMARY KEY,
                                  father_id       VARCHAR(32) NOT NULL COMMENT '父鼠ID',
                                  mother_id       VARCHAR(32) NOT NULL COMMENT '母鼠ID',
                                  mating_date     DATE NOT NULL COMMENT '交配日期',
                                  litter_size     INT DEFAULT NULL COMMENT '产仔数量',
                                  notes           TEXT DEFAULT NULL COMMENT '备注',
                                  created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,

                                  INDEX idx_father (father_id),
                                  INDEX idx_mother (mother_id),
                                  CONSTRAINT fk_breeding_father FOREIGN KEY (father_id) REFERENCES mice(mouse_id) ON DELETE CASCADE ON UPDATE CASCADE,
                                  CONSTRAINT fk_breeding_mother FOREIGN KEY (mother_id) REFERENCES mice(mouse_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='交配记录表';

-- ============================================================
-- 4️⃣ 用户/饲养员表
-- ============================================================
CREATE TABLE users (
                       id              BIGINT AUTO_INCREMENT PRIMARY KEY,
                       name            VARCHAR(64) NOT NULL COMMENT '姓名',
                       role            ENUM('researcher', 'caretaker', 'admin') DEFAULT 'researcher' COMMENT '角色',
                       contact         VARCHAR(128) DEFAULT NULL COMMENT '联系方式',
                       created_at      DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户信息表';


-- ============================================================
-- 5️⃣ 操作日志表
-- ============================================================
CREATE TABLE operation_logs (
                                id              BIGINT AUTO_INCREMENT PRIMARY KEY,
                                operator_id     BIGINT DEFAULT NULL COMMENT '操作人ID（关联 users.id）',
                                target_table    VARCHAR(32) NOT NULL COMMENT '目标表，如 mice / cages',
                                target_id       VARCHAR(32) NOT NULL COMMENT '目标对象业务ID',
                                operation_type  ENUM('add', 'edit', 'delete') NOT NULL COMMENT '操作类型',
                                change_detail   JSON DEFAULT NULL COMMENT '修改详情（JSON格式）',
                                created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,

                                INDEX idx_operator (operator_id),
                                CONSTRAINT fk_logs_user FOREIGN KEY (operator_id) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='操作日志表';
