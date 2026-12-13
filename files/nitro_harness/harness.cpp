#include <string>
#include <stdexcept>
#include <algorithm>
#include <cctype>
#include <cstring>
#include <arpa/inet.h>
#include <netinet/in.h>
#include <iostream>
#include <fstream>
#include "parse.inc"
int main(int argc, char** argv) {
  std::ifstream f(argv[1]);
  std::string line;
  while (std::getline(f, line)) {
    try { validateUrl(line); std::cout << "ACCEPT\n"; }
    catch (const std::exception& e) { std::cout << "REJECT\n"; std::cerr << "[" << line << "] " << e.what() << "\n"; }
  }
  return 0;
}
