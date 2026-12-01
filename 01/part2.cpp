#include <algorithm>
#include <fstream>
#include <iostream>
#include <numeric>
#include <unordered_map>
#include <vector>

int main ()
{
    std::ifstream inf;
    inf.open("input");

    using int_map = std::unordered_map<int, int>;
    int_map id_counts;

    int id;
    while (inf >> id) {
        id_counts[id] += 1;
    }
    std::cout << id_counts.size() << '\n';

    using ID_Record = std::pair<int, int>;
    std::vector<ID_Record> records;
    records.resize(id_counts.size());
    std::copy(id_counts.cbegin(), id_counts.cend(), records.begin());

    std::sort(records.begin(), records.end(), [](auto &a, auto &b) {
        return a.second < b.second;
    });

    const ID_Record init(1, 0);
    const auto bottom_product = std::accumulate(records.begin(), records.begin() + 3, init,
        [](ID_Record &a, ID_Record &b) {
        return ID_Record(a.first * b.first, 0);
    });

    const auto top_product = std::accumulate(records.rbegin(), records.rbegin() + 3, init,
        [](ID_Record &a, ID_Record &b) {
        return ID_Record(a.first * b.first, 0);
    });

    std::cout << "top: "    << top_product.first    << '\n';
    std::cout << "bottom: " << bottom_product.first << '\n';

    return 0;
}
