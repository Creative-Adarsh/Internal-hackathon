import { Test, TestingModule } from '@nestjs/testing';
import { MissingReportsService } from './missing-reports.service';

describe('MissingReportsService', () => {
  let service: MissingReportsService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [MissingReportsService],
    }).compile();

    service = module.get<MissingReportsService>(MissingReportsService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});
