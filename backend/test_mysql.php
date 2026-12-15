<?php
echo 'PHP works';
$link = new mysqli('127.0.0.1', 'root', '');
if ($link->connect_errno) {
    echo 'MySQL error: ' . $link->connect_error;
} else {
    echo 'MySQL connected';
}