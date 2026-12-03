function q_robot = RoboDK_Joints_UR12e()

robot = RoboDK_getRobot_UR12e();
q_robot = robot.Joints();
