function RoboDK_moveRobot_UR12e(q)

robot = RoboDK_getRobot_UR12e();

% robot.MoveJ(q);
robot.setJoints(q);
